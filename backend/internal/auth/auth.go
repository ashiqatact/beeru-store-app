package auth

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"golang.org/x/crypto/bcrypt"
)

var ErrInvalidCredentials = errors.New("invalid credentials")

type Session struct {
	UserID   string
	Username string
	Expires  time.Time
}

type Manager struct {
	pool *pgxpool.Pool
}

func New(pool *pgxpool.Pool) *Manager {
	return &Manager{pool: pool}
}

func (m *Manager) Login(ctx context.Context, w http.ResponseWriter, r *http.Request, username, password, ipAddress, userAgent string) error {
	username = strings.TrimSpace(username)
	var userID, passwordHash string
	var active bool
	err := m.pool.QueryRow(ctx,
		`SELECT id::text, password_hash, active FROM users WHERE username=$1 AND deleted_at IS NULL`,
		username,
	).Scan(&userID, &passwordHash, &active)
	if errors.Is(err, pgx.ErrNoRows) || err == nil && (!active || bcrypt.CompareHashAndPassword([]byte(passwordHash), []byte(password)) != nil) {
		if logErr := m.recordLogin(ctx, nil, username, false, ipAddress, userAgent); logErr != nil {
			slog.Error("failed to record login attempt", "error", logErr)
		}
		return ErrInvalidCredentials
	}
	if err != nil {
		return fmt.Errorf("look up login user: %w", err)
	}

	token, err := randomToken()
	if err != nil {
		return err
	}
	expiry := time.Now().Add(8 * time.Hour)
	tokenHash := sha256.Sum256([]byte(token))
	tx, err := m.pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)
	if _, err := tx.Exec(ctx, `INSERT INTO user_sessions(user_id,token_hash,expires_at) VALUES($1,$2,$3)`, userID, tokenHash[:], expiry); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE users SET last_login_at=now(), updated_at=now() WHERE id=$1`, userID); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return err
	}

	secure := r.TLS != nil || strings.EqualFold(r.Header.Get("X-Forwarded-Proto"), "https")
	http.SetCookie(w, &http.Cookie{
		Name:     "bru_session",
		Value:    token,
		Path:     "/",
		HttpOnly: true,
		Secure:   secure,
		SameSite: http.SameSiteStrictMode,
		MaxAge:   int((8 * time.Hour).Seconds()),
	})
	if err := m.recordLogin(ctx, &userID, username, true, ipAddress, userAgent); err != nil {
		slog.Error("failed to record successful login", "error", err, "user_id", userID)
	}
	return nil
}

func (m *Manager) Logout(ctx context.Context, w http.ResponseWriter, r *http.Request) error {
	if cookie, err := r.Cookie("bru_session"); err == nil {
		tokenHash := sha256.Sum256([]byte(cookie.Value))
		if _, err := m.pool.Exec(ctx, `DELETE FROM user_sessions WHERE token_hash=$1`, tokenHash[:]); err != nil {
			return err
		}
	}
	http.SetCookie(w, &http.Cookie{Name: "bru_session", Value: "", Path: "/", HttpOnly: true, Secure: r.TLS != nil || strings.EqualFold(r.Header.Get("X-Forwarded-Proto"), "https"), SameSite: http.SameSiteStrictMode, MaxAge: -1})
	return nil
}

func (m *Manager) Require(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		cookie, err := r.Cookie("bru_session")
		if err != nil {
			writeError(w, http.StatusUnauthorized, "authentication required")
			return
		}
		tokenHash := sha256.Sum256([]byte(cookie.Value))
		var session Session
		err = m.pool.QueryRow(r.Context(),
			`SELECT u.id::text,u.username,s.expires_at
			 FROM user_sessions s JOIN users u ON u.id=s.user_id
			 WHERE s.token_hash=$1 AND s.expires_at>now() AND u.active AND u.deleted_at IS NULL`,
			tokenHash[:]).Scan(&session.UserID, &session.Username, &session.Expires)
		if errors.Is(err, pgx.ErrNoRows) {
			if _, deleteErr := m.pool.Exec(r.Context(), `DELETE FROM user_sessions WHERE token_hash=$1 AND expires_at<=now()`, tokenHash[:]); deleteErr != nil {
				slog.Error("failed to remove expired session", "error", deleteErr)
			}
			writeError(w, http.StatusUnauthorized, "authentication required")
			return
		}
		if err != nil {
			writeError(w, http.StatusInternalServerError, "session validation failed")
			return
		}
		ctx := context.WithValue(r.Context(), sessionContextKey{}, session)
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

func RequirePermission(pool *pgxpool.Pool, permission string, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		session, ok := r.Context().Value(sessionContextKey{}).(Session)
		if !ok {
			writeError(w, http.StatusUnauthorized, "authentication required")
			return
		}
		var allowed bool
		err := pool.QueryRow(r.Context(),
			`SELECT EXISTS (
				SELECT 1 FROM user_roles ur
				JOIN role_permissions rp ON rp.role_id=ur.role_id
				JOIN permissions p ON p.id=rp.permission_id
				JOIN roles role ON role.id=ur.role_id AND role.active
				WHERE ur.user_id=$1 AND p.code=$2
			)`,
			session.UserID, permission).Scan(&allowed)
		if err != nil {
			writeError(w, http.StatusInternalServerError, "authorization check failed")
			return
		}
		if !allowed {
			writeError(w, http.StatusForbidden, "permission denied")
			return
		}
		next.ServeHTTP(w, r)
	})
}

func (m *Manager) Session(r *http.Request) (Session, bool) {
	return SessionFromContext(r.Context())
}

func SessionFromContext(ctx context.Context) (Session, bool) {
	session, ok := ctx.Value(sessionContextKey{}).(Session)
	return session, ok
}

type sessionContextKey struct{}

func (m *Manager) recordLogin(ctx context.Context, userID *string, username string, success bool, ipAddress, userAgent string) error {
	if userID == nil {
		_, err := m.pool.Exec(ctx,
			`INSERT INTO login_history(username, success, ip_address, user_agent) VALUES($1,$2,$3,$4)`,
			username, success, ipAddress, userAgent)
		return err
	}
	_, err := m.pool.Exec(ctx,
		`INSERT INTO login_history(user_id, username, success, ip_address, user_agent) VALUES($1::uuid,$2,$3,$4,$5)`,
		*userID, username, success, ipAddress, userAgent)
	return err
}

func writeError(w http.ResponseWriter, status int, message string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(map[string]string{"error": message})
}

func HashPassword(password string) (string, error) {
	hash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	return string(hash), err
}

func randomToken() (string, error) {
	value := make([]byte, 32)
	if _, err := rand.Read(value); err != nil {
		return "", err
	}
	return hex.EncodeToString(value), nil
}
