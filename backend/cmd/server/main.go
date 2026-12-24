package main

import (
	"context"
	"encoding/json"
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
		var count int
		if err := pool.QueryRow(r.Context(), `SELECT count(*) FROM users WHERE deleted_at IS NULL`).Scan(&count); err != nil || count != 0 {
			writeJSON(w, http.StatusConflict, map[string]any{"error": "initial setup has already been completed"})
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
			writeJSON(w, http.StatusUnauthorized, map[string]any{"error": "invalid credentials"})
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
		writeJSON(w, http.StatusOK, map[string]any{"username": session.Username})
	})))
	mux.Handle("/api/master/", authManager.Require(auth.RequirePermission(pool, "master.manage", masterdata.New(pool))))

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
