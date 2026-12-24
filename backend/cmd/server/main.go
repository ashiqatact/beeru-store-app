package main

import (
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/beeru-store/app/backend/internal/auth"
	"github.com/beeru-store/app/backend/internal/config"
	"github.com/beeru-store/app/backend/internal/database"
	"github.com/beeru-store/app/backend/internal/masterdata"
	"github.com/beeru-store/app/backend/internal/middleware"
	"github.com/beeru-store/app/backend/internal/operations"
)

type healthResponse struct {
	Status string `json:"status"`
}

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	slog.SetDefault(logger)

	cfg, err := config.Load()
	if err != nil {
		logger.Error("configuration failed", "error", err)
		os.Exit(1)
	}

	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	pool, err := database.Connect(ctx, cfg.DatabaseURL)
	if err != nil {
		logger.Error("database connection failed", "error", err)
		os.Exit(1)
	}
	defer pool.Close()

	if err := database.Migrate(cfg.DatabaseURL, cfg.MigrationsURL); err != nil {
		logger.Error("database migrations failed", "error", err)
		os.Exit(1)
	}

	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/health", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, healthResponse{Status: "ok"})
	})
	mux.HandleFunc("GET /api/ready", func(w http.ResponseWriter, r *http.Request) {
		ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
		defer cancel()
		if err := pool.Ping(ctx); err != nil {
			writeJSON(w, http.StatusServiceUnavailable, healthResponse{Status: "unavailable"})
			return
		}
		writeJSON(w, http.StatusOK, healthResponse{Status: "ready"})
	})

	authManager := auth.New(pool)
	ops := operations.New(pool)
	mux.HandleFunc("POST /api/auth/setup", func(w http.ResponseWriter, r *http.Request) {
		var request struct {
			Username string `json:"username"`
			Password string `json:"password"`
		}
		if err := json.NewDecoder(r.Body).Decode(&request); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]any{"error": "invalid JSON"})
			return
		}
		if len(request.Username) < 3 || len(request.Password) < 8 {
			writeJSON(w, http.StatusBadRequest, map[string]any{"error": "username and password do not meet requirements"})
			return
		}
		passwordHash, err := auth.HashPassword(request.Password)
		if err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "password could not be processed"})
			return
		}
		tx, err := pool.Begin(r.Context())
		if err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not start setup"})
			return
		}
		defer tx.Rollback(r.Context())
		if _, err := tx.Exec(r.Context(), `SELECT pg_advisory_xact_lock(71420319)`); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not lock initial setup"})
			return
		}
		var count int
		if err := tx.QueryRow(r.Context(), `SELECT count(*) FROM users WHERE deleted_at IS NULL`).Scan(&count); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not check setup status"})
			return
		}
		if count != 0 {
			writeJSON(w, http.StatusConflict, map[string]any{"error": "initial setup has already been completed"})
			return
		}
		var userID string
		if err := tx.QueryRow(r.Context(),
			`INSERT INTO users(username,password_hash,active) VALUES($1,$2,true) RETURNING id::text`,
			request.Username, passwordHash).Scan(&userID); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]any{"error": "could not create initial user"})
			return
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO role_permissions(role_id,permission_id)
			 SELECT r.id,p.id FROM roles r CROSS JOIN permissions p
			 WHERE r.code='administrator'
			 ON CONFLICT DO NOTHING`); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not assign permissions"})
			return
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO user_roles(user_id,role_id)
			 SELECT $1::uuid,r.id FROM roles r WHERE r.code='administrator'
			 ON CONFLICT DO NOTHING`, userID); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not assign administrator role"})
			return
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO audit_events(actor_user_id,action,entity_type,entity_id,details)
			 VALUES($1::uuid,'initial_setup','user',$1::uuid,jsonb_build_object('username',$2::text))`,
			userID, request.Username); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not audit initial setup"})
			return
		}
		if err := tx.Commit(r.Context()); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not complete setup"})
			return
		}
		writeJSON(w, http.StatusCreated, map[string]any{"status": "configured"})
	})
	mux.HandleFunc("POST /api/auth/login", func(w http.ResponseWriter, r *http.Request) {
		var request struct {
			Username string `json:"username"`
			Password string `json:"password"`
		}
		if err := json.NewDecoder(r.Body).Decode(&request); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]any{"error": "invalid JSON"})
			return
		}
		err := authManager.Login(r.Context(), w, r, request.Username, request.Password, r.RemoteAddr, r.UserAgent())
		if err != nil {
			if errors.Is(err, auth.ErrInvalidCredentials) {
				writeJSON(w, http.StatusUnauthorized, map[string]any{"error": "invalid credentials"})
				return
			}
			logger.Error("login failed", "error", err)
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "login failed"})
			return
		}
		writeJSON(w, http.StatusOK, map[string]any{"status": "authenticated", "username": request.Username})
	})
	mux.HandleFunc("POST /api/auth/logout", func(w http.ResponseWriter, r *http.Request) {
		if err := authManager.Logout(r.Context(), w, r); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "logout failed"})
			return
		}
		writeJSON(w, http.StatusOK, map[string]any{"status": "logged out"})
	})
	mux.Handle("/api/auth/me", authManager.Require(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		session, _ := authManager.Session(r)
		var permissions []string
		if err := pool.QueryRow(r.Context(),
			`SELECT COALESCE(array_agg(DISTINCT p.code ORDER BY p.code),ARRAY[]::text[])
			 FROM user_roles ur
			 JOIN roles role ON role.id=ur.role_id AND role.active
			 JOIN role_permissions rp ON rp.role_id=role.id
			 JOIN permissions p ON p.id=rp.permission_id
			 WHERE ur.user_id=$1`,
			session.UserID).Scan(&permissions); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]any{"error": "could not load permissions"})
			return
		}
		writeJSON(w, http.StatusOK, map[string]any{"username": session.Username, "permissions": permissions})
	})))
	mux.Handle("GET /api/master/", authManager.Require(auth.RequirePermission(pool, "master.read", masterdata.New(pool))))
	mux.Handle("POST /api/master/", authManager.Require(auth.RequirePermission(pool, "master.manage", masterdata.New(pool))))
	mux.Handle("PUT /api/master/", authManager.Require(auth.RequirePermission(pool, "master.manage", masterdata.New(pool))))
	mux.Handle("DELETE /api/master/", authManager.Require(auth.RequirePermission(pool, "master.manage", masterdata.New(pool))))
	read := func(handler http.Handler) http.Handler {
		return authManager.Require(auth.RequirePermission(pool, "inventory.read", handler))
	}
	inventoryWrite := func(handler http.Handler) http.Handler {
		return authManager.Require(auth.RequirePermission(pool, "inventory.manage", handler))
	}
	procurementRead := func(handler http.Handler) http.Handler {
		return authManager.Require(auth.RequirePermission(pool, "procurement.read", handler))
	}
	procurementWrite := func(handler http.Handler) http.Handler {
		return authManager.Require(auth.RequirePermission(pool, "procurement.manage", handler))
	}
	mux.Handle("GET /api/dashboard", read(http.HandlerFunc(ops.Dashboard)))
	mux.Handle("GET /api/inventory/devices", read(http.HandlerFunc(ops.Devices)))
	mux.Handle("POST /api/inventory/devices", inventoryWrite(http.HandlerFunc(ops.Devices)))
	mux.Handle("GET /api/inventory/consumables", read(http.HandlerFunc(ops.Consumables)))
	mux.Handle("POST /api/inventory/consumables", inventoryWrite(http.HandlerFunc(ops.Consumables)))
	mux.Handle("GET /api/inventory/batches", read(http.HandlerFunc(ops.Batches)))
	mux.Handle("GET /api/inventory/models", read(http.HandlerFunc(ops.Models)))
	mux.Handle("POST /api/inventory/models", inventoryWrite(http.HandlerFunc(ops.Models)))
	mux.Handle("POST /api/inventory/issues", inventoryWrite(http.HandlerFunc(ops.Issue)))
	mux.Handle("POST /api/inventory/returns", inventoryWrite(http.HandlerFunc(ops.Return)))
	mux.Handle("POST /api/inventory/transfers", inventoryWrite(http.HandlerFunc(ops.Transfer)))
	mux.Handle("POST /api/inventory/device-movements", inventoryWrite(http.HandlerFunc(ops.DeviceMovement)))
	mux.Handle("POST /api/inventory/disposals", inventoryWrite(http.HandlerFunc(ops.Dispose)))
	mux.Handle("POST /api/inventory/adjustments", inventoryWrite(http.HandlerFunc(ops.Adjustment)))
	mux.Handle("POST /api/inventory/verifications", inventoryWrite(http.HandlerFunc(ops.Verify)))
	mux.Handle("GET /api/inventory/verifications", read(http.HandlerFunc(ops.Verifications)))
	mux.Handle("GET /api/inventory/verifications/{id}/lines", read(http.HandlerFunc(ops.VerificationLines)))
	mux.Handle("PUT /api/inventory/verifications/{id}/lines", inventoryWrite(http.HandlerFunc(ops.VerificationLines)))
	mux.Handle("POST /api/inventory/verifications/{id}/approve", inventoryWrite(http.HandlerFunc(ops.ApproveVerification)))
	mux.Handle("GET /api/procurement/requests", procurementRead(http.HandlerFunc(ops.Requests)))
	mux.Handle("POST /api/procurement/requests", procurementWrite(http.HandlerFunc(ops.Requests)))
	mux.Handle("POST /api/procurement/requests/{id}/{action}", procurementWrite(http.HandlerFunc(ops.RequestAction)))
	mux.Handle("GET /api/procurement/orders", procurementRead(http.HandlerFunc(ops.Orders)))
	mux.Handle("POST /api/procurement/orders", procurementWrite(http.HandlerFunc(ops.Orders)))
	mux.Handle("GET /api/procurement/order-items", procurementRead(http.HandlerFunc(ops.OrderItems)))
	mux.Handle("POST /api/procurement/receipts", procurementWrite(http.HandlerFunc(ops.Receive)))
	mux.Handle("GET /api/reports/transactions", read(http.HandlerFunc(ops.Transactions)))
	mux.Handle("GET /api/reports/stock", read(http.HandlerFunc(ops.StockReport)))
	userAdmin := func(handler http.Handler) http.Handler {
		return authManager.Require(auth.RequirePermission(pool, "users.manage", handler))
	}
	auditRead := func(handler http.Handler) http.Handler {
		return authManager.Require(auth.RequirePermission(pool, "audit.read", handler))
	}
	mux.Handle("GET /api/admin/users", userAdmin(http.HandlerFunc(ops.Users)))
	mux.Handle("POST /api/admin/users", userAdmin(http.HandlerFunc(ops.Users)))
	mux.Handle("PUT /api/admin/users/{id}", userAdmin(http.HandlerFunc(ops.UserStatus)))
	mux.Handle("GET /api/admin/roles", userAdmin(http.HandlerFunc(ops.Roles)))
	mux.Handle("GET /api/admin/audit", auditRead(http.HandlerFunc(ops.Audit)))

	handler := middleware.RequestID(middleware.Recovery(logger)(mux))
	server := &http.Server{
		Addr:              ":" + cfg.HTTPPort,
		Handler:           handler,
		ReadHeaderTimeout: 5 * time.Second,
	}

	go func() {
		logger.Info("server starting", "address", server.Addr)
		if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			logger.Error("server failed", "error", err)
			os.Exit(1)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop

	ctx, cancel = context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := server.Shutdown(ctx); err != nil {
		logger.Error("server shutdown failed", "error", err)
	}
}

func writeJSON(w http.ResponseWriter, status int, value any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	if err := json.NewEncoder(w).Encode(value); err != nil {
		slog.Error("failed to encode JSON response", "error", err)
	}
}
