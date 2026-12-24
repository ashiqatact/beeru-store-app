package masterdata

import (
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
	"strconv"
	"strings"

	"github.com/beeru-store/app/backend/internal/auth"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

var ErrInvalidTable = errors.New("invalid lookup table")

type Config struct {
	Table  string
	Fields map[string]string
	Name   string
}

var Definitions = map[string]Config{
	"buildings":            {Table: "buildings", Name: "Buildings", Fields: map[string]string{"name_en": "text", "name_ar": "text", "location": "text", "active": "bool"}},
	"stores":               {Table: "stores", Name: "Stores", Fields: map[string]string{"building_id": "uuid", "code": "text", "name_en": "text", "name_ar": "text", "active": "bool"}},
	"departments":          {Table: "departments", Name: "Departments", Fields: map[string]string{"code": "text", "name_en": "text", "name_ar": "text", "active": "bool"}},
	"sections":             {Table: "sections", Name: "Sections", Fields: map[string]string{"department_id": "uuid", "code": "text", "name_en": "text", "name_ar": "text", "active": "bool"}},
	"employees":            {Table: "employees", Name: "Employees", Fields: map[string]string{"name_en": "text", "name_ar": "text", "identification_number": "text", "job_number": "text", "job_title": "text", "floor": "text", "room": "text", "telephone": "text", "mobile": "text", "email": "text", "status": "text"}},
	"categories":           {Table: "categories", Name: "Categories", Fields: map[string]string{"code": "text", "name_en": "text", "name_ar": "text", "active": "bool"}},
	"vendors":              {Table: "vendors", Name: "Vendors", Fields: map[string]string{"name_en": "text", "name_ar": "text", "contact_person": "text", "telephone": "text", "email": "text", "address": "text", "notes": "text", "active": "bool"}},
	"manufacturers":        {Table: "manufacturers", Name: "Manufacturers", Fields: map[string]string{"name": "text", "name_ar": "text", "active": "bool"}},
	"device-types":         {Table: "device_types", Name: "Device Types", Fields: map[string]string{"code": "text", "name_en": "text", "name_ar": "text", "is_consumable": "bool", "active": "bool"}},
	"conditions":           {Table: "conditions", Name: "Conditions", Fields: map[string]string{"code": "text", "name_en": "text", "name_ar": "text", "active": "bool"}},
	"device-statuses":      {Table: "device_statuses", Name: "Device Statuses", Fields: map[string]string{"code": "text", "name_en": "text", "name_ar": "text", "active": "bool"}},
	"movement-types":       {Table: "movement_types", Name: "Movement Types", Fields: map[string]string{"code": "text", "name_en": "text", "name_ar": "text", "active": "bool"}},
	"transaction-purposes": {Table: "transaction_purposes", Name: "Transaction Purposes", Fields: map[string]string{"code": "text", "name_en": "text", "name_ar": "text", "description": "text", "active": "bool"}},
}

type Handler struct{ pool *pgxpool.Pool }

func New(pool *pgxpool.Pool) *Handler { return &Handler{pool: pool} }

func (h *Handler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	parts := strings.Split(strings.Trim(r.URL.Path, "/"), "/")
	if len(parts) < 3 {
		writeError(w, 404, "lookup resource not found")
		return
	}
	name := parts[2]
	config, ok := Definitions[name]
	if !ok {
		writeError(w, 404, ErrInvalidTable.Error())
		return
	}
	if len(parts) == 3 {
		switch r.Method {
		case http.MethodGet:
			h.list(w, r, config)
		case http.MethodPost:
			h.create(w, r, config)
		default:
			writeError(w, 405, "method not allowed")
		}
		return
	}
	id := parts[3]
	switch r.Method {
	case http.MethodPut:
		h.update(w, r, config, id)
	case http.MethodDelete:
		h.delete(w, r, config, id)
	default:
		writeError(w, 405, "method not allowed")
	}
}

func (h *Handler) list(w http.ResponseWriter, r *http.Request, config Config) {
	fields := make([]string, 0, len(config.Fields)+1)
	for field := range config.Fields {
		fields = append(fields, field)
	}
	rows, err := h.pool.Query(r.Context(),
		`SELECT id::text AS id, `+strings.Join(fields, ",")+` FROM `+config.Table+` WHERE deleted_at IS NULL ORDER BY created_at DESC`)
	if err != nil {
		writeError(w, 500, "failed to load records")
		return
	}
	defer rows.Close()
	data, err := pgx.CollectRows(rows, pgx.RowToMap)
	if err != nil {
		writeError(w, 500, "failed to read records")
		return
	}
	writeJSON(w, 200, map[string]any{"items": data})
}

func (h *Handler) create(w http.ResponseWriter, r *http.Request, config Config) {
	values, err := decodeValues(r, config)
	if err != nil {
		writeError(w, 400, err.Error())
		return
	}
	if len(values) == 0 {
		writeError(w, 400, "at least one field is required")
		return
	}
	columns, args, placeholders := buildInsert(values)
	query := `INSERT INTO ` + config.Table + ` (` + strings.Join(columns, ",") + `) VALUES (` + strings.Join(placeholders, ",") + `) RETURNING id::text`
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start record creation")
		return
	}
	defer tx.Rollback(r.Context())
	var id string
	if err := tx.QueryRow(r.Context(), query, args...).Scan(&id); err != nil {
		writeError(w, 400, "failed to create record")
		return
	}
	if err := recordAudit(r, tx, config, id, "created"); err != nil {
		slog.Error("failed to audit master record creation", "error", err, "table", config.Table, "record_id", id)
		writeError(w, 500, "failed to audit record creation")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "failed to save record")
		return
	}
	writeJSON(w, 201, map[string]any{"id": id})
}

func (h *Handler) update(w http.ResponseWriter, r *http.Request, config Config, id string) {
	values, err := decodeValues(r, config)
	if err != nil {
		writeError(w, 400, err.Error())
		return
	}
	if len(values) == 0 {
		writeError(w, 400, "at least one field is required")
		return
	}
	sets, args := buildUpdate(values)
	args = append(args, id)
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start record update")
		return
	}
	defer tx.Rollback(r.Context())
	command, err := tx.Exec(r.Context(),
		`UPDATE `+config.Table+` SET `+strings.Join(sets, ",")+`, updated_at=now() WHERE id=$`+placeholder(len(args))+`::uuid AND deleted_at IS NULL`,
		args...)
	if err != nil {
		slog.Error("failed to update master record", "error", err, "table", config.Table, "record_id", id)
		writeError(w, 500, "failed to update record")
		return
	}
	if command.RowsAffected() != 1 {
		writeError(w, 404, "record not found")
		return
	}
	if err := recordAudit(r, tx, config, id, "updated"); err != nil {
		slog.Error("failed to audit master record update", "error", err, "table", config.Table, "record_id", id)
		writeError(w, 500, "failed to audit record update")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "failed to save record update")
		return
	}
	writeJSON(w, 200, map[string]any{"id": id})
}

func (h *Handler) delete(w http.ResponseWriter, r *http.Request, config Config, id string) {
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start record deactivation")
		return
	}
	defer tx.Rollback(r.Context())
	command, err := tx.Exec(r.Context(),
		`UPDATE `+config.Table+` SET deleted_at=now(), updated_at=now() WHERE id=$1::uuid AND deleted_at IS NULL`, id)
	if err != nil {
		slog.Error("failed to deactivate master record", "error", err, "table", config.Table, "record_id", id)
		writeError(w, 500, "failed to deactivate record")
		return
	}
	if command.RowsAffected() != 1 {
		writeError(w, 404, "record not found")
		return
	}
	if err := recordAudit(r, tx, config, id, "deactivated"); err != nil {
		slog.Error("failed to audit master record deactivation", "error", err, "table", config.Table, "record_id", id)
		writeError(w, 500, "failed to audit record deactivation")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "failed to save record deactivation")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

func recordAudit(r *http.Request, tx pgx.Tx, config Config, id, action string) error {
	session, ok := auth.SessionFromContext(r.Context())
	if !ok {
		return errors.New("authenticated session is missing")
	}
	_, err := tx.Exec(r.Context(),
		`INSERT INTO audit_events(actor_user_id,action,entity_type,entity_id,details)
		 VALUES($1::uuid,$2,'master_data',$3::uuid,jsonb_build_object('table',$4::text))`,
		session.UserID, action, id, config.Table)
	return err
}

func decodeValues(r *http.Request, config Config) (map[string]any, error) {
	var raw map[string]any
	if err := json.NewDecoder(r.Body).Decode(&raw); err != nil {
		return nil, errors.New("invalid JSON")
	}
	values := make(map[string]any)
	for key, kind := range config.Fields {
		value, exists := raw[key]
		if !exists {
			continue
		}
		switch kind {
		case "bool":
			typed, ok := value.(bool)
			if !ok {
				return nil, errors.New(key + " must be a boolean")
			}
			values[key] = typed
		case "uuid", "text":
			if kind == "uuid" {
				typed, ok := value.(string)
				if !ok || typed == "" {
					values[key] = nil
				} else {
					values[key] = typed
				}
			} else if value == nil {
				values[key] = nil
			} else {
				typed, ok := value.(string)
				if !ok {
					return nil, errors.New(key + " must be a string")
				}
				values[key] = typed
			}
		}
	}
	return values, nil
}

func buildInsert(values map[string]any) ([]string, []any, []string) {
	columns := make([]string, 0, len(values))
	args := make([]any, 0, len(values))
	placeholders := make([]string, 0, len(values))
	i := 1
	for key, value := range values {
		columns = append(columns, key)
		args = append(args, value)
		placeholders = append(placeholders, "$"+placeholder(i))
		i++
	}
	return columns, args, placeholders
}

func buildUpdate(values map[string]any) ([]string, []any) {
	sets := make([]string, 0, len(values))
	args := make([]any, 0, len(values))
	i := 1
	for key, value := range values {
		sets = append(sets, key+`=$`+placeholder(i))
		args = append(args, value)
		i++
	}
	return sets, args
}

func placeholder(value int) string {
	return strconv.Itoa(value)
}

func writeJSON(w http.ResponseWriter, status int, value any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(value)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]any{"error": message})
}
