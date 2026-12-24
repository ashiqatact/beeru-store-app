package operations

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"log/slog"
	"math"
	"net/http"
	"strconv"
	"strings"
	"time"

	"github.com/beeru-store/app/backend/internal/auth"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type Handler struct {
	pool *pgxpool.Pool
}

func New(pool *pgxpool.Pool) *Handler { return &Handler{pool: pool} }

func (h *Handler) Dashboard(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	var data struct {
		Devices          int64            `json:"devices"`
		AssignedDevices  int64            `json:"assigned_devices"`
		AvailableDevices int64            `json:"available_devices"`
		ConsumableUnits  float64          `json:"consumable_units"`
		Stores           int64            `json:"stores"`
		Employees        int64            `json:"employees"`
		LowStock         int64            `json:"low_stock"`
		OutOfStock       int64            `json:"out_of_stock"`
		PendingRequests  int64            `json:"pending_requests"`
		OpenOrders       int64            `json:"open_orders"`
		Recent           []map[string]any `json:"recent_transactions"`
		Monthly          []map[string]any `json:"monthly_activity"`
		ByType           []map[string]any `json:"transactions_by_type"`
	}
	queries := []struct {
		dest  any
		query string
	}{
		{&data.Devices, `SELECT count(*) FROM serialized_assets WHERE deleted_at IS NULL`},
		{&data.AssignedDevices, `SELECT count(*) FROM serialized_assets WHERE employee_id IS NOT NULL AND deleted_at IS NULL`},
		{&data.AvailableDevices, `SELECT count(*) FROM serialized_assets WHERE store_id IS NOT NULL AND employee_id IS NULL AND deleted_at IS NULL`},
		{&data.ConsumableUnits, `SELECT COALESCE(sum(quantity),0)::float8 FROM consumable_balances`},
		{&data.Stores, `SELECT count(*) FROM stores WHERE deleted_at IS NULL AND active`},
		{&data.Employees, `SELECT count(*) FROM employees WHERE deleted_at IS NULL AND status='active'`},
		{&data.LowStock, `SELECT count(*) FROM (SELECT p.id,COALESCE(sum(b.quantity),0) q FROM consumable_products p LEFT JOIN consumable_batches cb ON cb.product_id=p.id LEFT JOIN consumable_balances b ON b.batch_id=cb.id WHERE p.active AND p.deleted_at IS NULL GROUP BY p.id,p.reorder_level HAVING COALESCE(sum(b.quantity),0)>0 AND COALESCE(sum(b.quantity),0)<=p.reorder_level) s`},
		{&data.OutOfStock, `SELECT count(*) FROM (SELECT p.id FROM consumable_products p LEFT JOIN consumable_batches cb ON cb.product_id=p.id LEFT JOIN consumable_balances b ON b.batch_id=cb.id WHERE p.active AND p.deleted_at IS NULL GROUP BY p.id HAVING COALESCE(sum(b.quantity),0)=0) s`},
		{&data.PendingRequests, `SELECT count(*) FROM purchase_requests WHERE status IN ('submitted','approved')`},
		{&data.OpenOrders, `SELECT count(*) FROM purchase_orders WHERE status IN ('issued','partially_received')`},
	}
	for _, query := range queries {
		if err := h.pool.QueryRow(ctx, query.query).Scan(query.dest); err != nil {
			writeError(w, 500, "could not load dashboard metrics")
			return
		}
	}
	var err error
	data.Recent, err = queryMaps(ctx, h.pool,
		`SELECT t.id::text,t.transaction_number,t.transaction_type,t.transaction_date,
		        COALESCE(s.name_en,'') store_name,COALESCE(e.name_en,e.name_ar,'') employee_name,t.remarks
		 FROM stock_transactions t LEFT JOIN stores s ON s.id=t.source_store_id
		 LEFT JOIN employees e ON e.id=t.employee_id
		 ORDER BY t.transaction_date DESC LIMIT 8`)
	if err != nil {
		writeError(w, 500, "could not load recent transactions")
		return
	}
	data.Monthly, err = queryMaps(ctx, h.pool,
		`SELECT to_char(months.month,'Mon') AS month,
		 count(t.id) FILTER (WHERE t.transaction_type='issue') issues,
		 count(t.id) FILTER (WHERE t.transaction_type='purchase_receipt') receipts,
		 count(t.id) FILTER (WHERE t.transaction_type='transfer') transfers
		 FROM generate_series(date_trunc('month',now())-interval '5 months',date_trunc('month',now()),interval '1 month') months(month)
		 LEFT JOIN stock_transactions t ON date_trunc('month',t.transaction_date)=months.month AND t.status='posted'
		 GROUP BY months.month ORDER BY months.month`)
	if err != nil {
		writeError(w, 500, "could not load monthly activity")
		return
	}
	data.ByType, err = queryMaps(ctx, h.pool,
		`SELECT transaction_type AS name,count(*) AS value FROM stock_transactions
		 WHERE transaction_date >= now()-interval '30 days' AND status='posted'
		 GROUP BY transaction_type ORDER BY value DESC`)
	if err != nil {
		writeError(w, 500, "could not load transaction summary")
		return
	}
	writeJSON(w, 200, data)
}

func (h *Handler) Devices(w http.ResponseWriter, r *http.Request) {
	switch r.Method {
	case http.MethodGet:
		items, err := queryMaps(r.Context(), h.pool,
			`SELECT a.id::text,a.device_name,a.device_code,a.serial_number,a.asset_tag,a.mac_address,
			        a.warranty_expiry,a.location,a.verified,
			        COALESCE(m.model_name,'') model_name,COALESCE(s.name_en,'') store_name,
			        COALESCE(e.name_en,e.name_ar,'') employee_name,COALESCE(ds.name_en,'') status_name,
			        COALESCE(c.name_en,'') condition_name
			 FROM serialized_assets a LEFT JOIN device_models m ON m.id=a.model_id
			 LEFT JOIN stores s ON s.id=a.store_id LEFT JOIN employees e ON e.id=a.employee_id
			 LEFT JOIN device_statuses ds ON ds.id=a.status_id LEFT JOIN conditions c ON c.id=a.condition_id
			 WHERE a.deleted_at IS NULL ORDER BY a.created_at DESC LIMIT 500`)
		if err != nil {
			writeError(w, 500, "could not load devices")
			return
		}
		writeJSON(w, 200, map[string]any{"items": items})
	case http.MethodPost:
		h.createDevice(w, r)
	default:
		writeError(w, 405, "method not allowed")
	}
}

func (h *Handler) createDevice(w http.ResponseWriter, r *http.Request) {
	var body struct {
		DeviceName    string   `json:"device_name"`
		DeviceCode    *string  `json:"device_code"`
		ModelID       *string  `json:"model_id"`
		SerialNumber  *string  `json:"serial_number"`
		AssetTag      *string  `json:"asset_tag"`
		MACAddress    *string  `json:"mac_address"`
		StoreID       *string  `json:"store_id"`
		EmployeeID    *string  `json:"employee_id"`
		StatusID      *string  `json:"status_id"`
		ConditionID   *string  `json:"condition_id"`
		Warranty      *string  `json:"warranty_expiry"`
		Location      *string  `json:"location"`
		Remarks       *string  `json:"remarks"`
		PurchasePrice *float64 `json:"purchase_price"`
	}
	if err := decode(r, &body); err != nil || strings.TrimSpace(body.DeviceName) == "" {
		writeError(w, 400, "device_name is required")
		return
	}
	var id string
	err := h.pool.QueryRow(r.Context(),
		`INSERT INTO serialized_assets(device_name,device_code,model_id,serial_number,asset_tag,mac_address,store_id,employee_id,status_id,condition_id,warranty_expiry,location,remarks,purchase_price)
		 VALUES($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14) RETURNING id::text`,
		body.DeviceName, body.DeviceCode, body.ModelID, body.SerialNumber, body.AssetTag, body.MACAddress,
		body.StoreID, body.EmployeeID, body.StatusID, body.ConditionID, body.Warranty, body.Location, body.Remarks, body.PurchasePrice).Scan(&id)
	if err != nil {
		writeError(w, 400, "could not create device; check duplicate identifiers and references")
		return
	}
	writeJSON(w, 201, map[string]string{"id": id})
}

func (h *Handler) Consumables(w http.ResponseWriter, r *http.Request) {
	switch r.Method {
	case http.MethodGet:
		items, err := queryMaps(r.Context(), h.pool,
			`SELECT p.id::text product_id,p.name,p.unit_of_measure,p.reorder_level,
			        COALESCE(sum(b.quantity),0)::float8 quantity,
			        count(DISTINCT cb.id) batches
			 FROM consumable_products p LEFT JOIN consumable_batches cb ON cb.product_id=p.id
			 LEFT JOIN consumable_balances b ON b.batch_id=cb.id
			 WHERE p.deleted_at IS NULL GROUP BY p.id ORDER BY p.name LIMIT 500`)
		if err != nil {
			writeError(w, 500, "could not load consumable stock")
			return
		}
		writeJSON(w, 200, map[string]any{"items": items})
	case http.MethodPost:
		h.openingStock(w, r)
	default:
		writeError(w, 405, "method not allowed")
	}
}

func (h *Handler) Batches(w http.ResponseWriter, r *http.Request) {
	storeID := r.URL.Query().Get("store_id")
	items, err := queryMaps(r.Context(), h.pool,
		`SELECT cb.id::text batch_id,p.id::text product_id,p.name,cb.batch_number,
		        s.name_en store_name,b.quantity::float8,p.unit_of_measure
		 FROM consumable_balances b JOIN consumable_batches cb ON cb.id=b.batch_id
		 JOIN consumable_products p ON p.id=cb.product_id JOIN stores s ON s.id=b.store_id
		 WHERE b.quantity>0 AND ($1='' OR b.store_id=$1::uuid) ORDER BY p.name,cb.batch_number`,
		storeID)
	if err != nil {
		writeError(w, 500, "could not load available batches")
		return
	}
	writeJSON(w, 200, map[string]any{"items": items})
}

func (h *Handler) openingStock(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Name        string  `json:"name"`
		Unit        string  `json:"unit_of_measure"`
		StoreID     string  `json:"store_id"`
		Quantity    float64 `json:"quantity"`
		BatchNumber *string `json:"batch_number"`
		Reorder     float64 `json:"reorder_level"`
	}
	if err := decode(r, &body); err != nil || strings.TrimSpace(body.Name) == "" || body.StoreID == "" || body.Quantity <= 0 {
		writeError(w, 400, "name, store_id, and positive quantity are required")
		return
	}
	if body.Unit == "" {
		body.Unit = "each"
	}
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start stock entry")
		return
	}
	defer tx.Rollback(r.Context())
	var productID, batchID, transactionID string
	if err := tx.QueryRow(r.Context(),
		`INSERT INTO consumable_products(name,unit_of_measure,reorder_level) VALUES($1,$2,$3) RETURNING id::text`,
		strings.TrimSpace(body.Name), body.Unit, body.Reorder).Scan(&productID); err != nil {
		writeError(w, 400, "could not create product")
		return
	}
	if err := tx.QueryRow(r.Context(),
		`INSERT INTO consumable_batches(product_id,batch_number) VALUES($1,$2) RETURNING id::text`,
		productID, body.BatchNumber).Scan(&batchID); err != nil {
		writeError(w, 400, "could not create stock batch")
		return
	}
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO consumable_balances(store_id,batch_id,quantity) VALUES($1,$2,$3)`,
		body.StoreID, batchID, body.Quantity); err != nil {
		writeError(w, 400, "could not record opening quantity")
		return
	}
	transactionID, err = insertTransaction(r, tx, "opening_balance", nil, &body.StoreID, nil, nil, "Opening stock")
	if err != nil {
		writeError(w, 500, "could not create opening stock transaction")
		return
	}
	if err := insertLine(r, tx, transactionID, &productID, &batchID, nil, body.Quantity, body.Quantity, nil, nil, &body.StoreID); err != nil {
		writeError(w, 500, "could not record opening stock ledger")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit opening stock")
		return
	}
	writeJSON(w, 201, map[string]string{"product_id": productID, "batch_id": batchID, "transaction_id": transactionID})
}

func (h *Handler) Issue(w http.ResponseWriter, r *http.Request) {
	var body struct {
		StoreID    string  `json:"store_id"`
		EmployeeID string  `json:"employee_id"`
		PurposeID  *string `json:"purpose_id"`
		Reference  string  `json:"reference_document"`
		Remarks    string  `json:"remarks"`
		Ticket     string  `json:"ticket_number"`
		Lines      []struct {
			BatchID  string  `json:"batch_id"`
			Quantity float64 `json:"quantity"`
		} `json:"lines"`
	}
	if err := decode(r, &body); err != nil || body.StoreID == "" || len(body.Lines) == 0 {
		writeError(w, 400, "store_id and at least one issue line are required")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start issue")
		return
	}
	defer tx.Rollback(r.Context())
	var employee *string
	if body.EmployeeID != "" {
		employee = &body.EmployeeID
	}
	transactionID, err := insertTransaction(r, tx, "issue", &body.StoreID, nil, employee, body.PurposeID, body.Remarks)
	if err != nil {
		writeError(w, 500, "could not create issue transaction")
		return
	}
	for _, line := range body.Lines {
		var available float64
		var productID string
		err := tx.QueryRow(r.Context(),
			`SELECT b.quantity::float8,cb.product_id::text FROM consumable_balances b
			 JOIN consumable_batches cb ON cb.id=b.batch_id WHERE b.store_id=$1 AND b.batch_id=$2 FOR UPDATE`,
			body.StoreID, line.BatchID).Scan(&available, &productID)
		if err != nil || line.Quantity <= 0 || available < line.Quantity {
			writeError(w, 409, "insufficient stock or invalid batch")
			return
		}
		if _, err := tx.Exec(r.Context(),
			`UPDATE consumable_balances SET quantity=quantity-$3,updated_at=now() WHERE store_id=$1 AND batch_id=$2`,
			body.StoreID, line.BatchID, line.Quantity); err != nil {
			writeError(w, 500, "could not update stock balance")
			return
		}
		batch := line.BatchID
		if err := insertLine(r, tx, transactionID, &productID, &batch, nil, line.Quantity, -line.Quantity, nil, &body.StoreID, nil); err != nil {
			writeError(w, 500, "could not create issue ledger line")
			return
		}
	}
	if _, err := tx.Exec(r.Context(), `UPDATE stock_transactions SET reference_document=$2,processed_by=$3 WHERE id=$1`, transactionID, body.Reference, session.UserID); err != nil {
		writeError(w, 500, "could not finalize issue")
		return
	}
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO consumable_issues(transaction_id,ticket_number,recipient_employee_id,created_by)
		 VALUES($1,$2,$3,$4)`, transactionID, body.Ticket, employee, session.UserID); err != nil {
		writeError(w, 500, "could not create issue record")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit issue")
		return
	}
	writeJSON(w, 201, map[string]string{"transaction_id": transactionID})
}

func (h *Handler) Return(w http.ResponseWriter, r *http.Request) {
	var body struct {
		StoreID    string  `json:"store_id"`
		EmployeeID *string `json:"employee_id"`
		Remarks    string  `json:"remarks"`
		Lines      []struct {
			BatchID  string  `json:"batch_id"`
			Quantity float64 `json:"quantity"`
		} `json:"lines"`
	}
	if err := decode(r, &body); err != nil || body.StoreID == "" || len(body.Lines) == 0 {
		writeError(w, 400, "store_id and at least one returned line are required")
		return
	}
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start return")
		return
	}
	defer tx.Rollback(r.Context())
	transactionID, err := insertTransaction(r, tx, "return", nil, &body.StoreID, body.EmployeeID, nil, body.Remarks)
	if err != nil {
		writeError(w, 500, "could not create return transaction")
		return
	}
	for _, line := range body.Lines {
		if line.Quantity <= 0 {
			writeError(w, 400, "returned quantity must be positive")
			return
		}
		var productID string
		if err := tx.QueryRow(r.Context(), `SELECT product_id::text FROM consumable_batches WHERE id=$1::uuid`, line.BatchID).Scan(&productID); err != nil {
			writeError(w, 404, "batch not found")
			return
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO consumable_balances(store_id,batch_id,quantity) VALUES($1,$2,$3)
			 ON CONFLICT(store_id,batch_id) DO UPDATE SET quantity=consumable_balances.quantity+EXCLUDED.quantity,updated_at=now()`,
			body.StoreID, line.BatchID, line.Quantity); err != nil {
			writeError(w, 500, "could not add returned stock")
			return
		}
		batchID := line.BatchID
		if err := insertLine(r, tx, transactionID, &productID, &batchID, nil, line.Quantity, line.Quantity, nil, nil, &body.StoreID); err != nil {
			writeError(w, 500, "could not record returned stock")
			return
		}
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit return")
		return
	}
	writeJSON(w, 201, map[string]string{"transaction_id": transactionID})
}

func (h *Handler) Transfer(w http.ResponseWriter, r *http.Request) {
	var body struct {
		SourceStoreID      string `json:"source_store_id"`
		DestinationStoreID string `json:"destination_store_id"`
		Remarks            string `json:"remarks"`
		Lines              []struct {
			BatchID  string  `json:"batch_id"`
			Quantity float64 `json:"quantity"`
		} `json:"lines"`
	}
	if err := decode(r, &body); err != nil || body.SourceStoreID == "" || body.DestinationStoreID == "" ||
		body.SourceStoreID == body.DestinationStoreID || len(body.Lines) == 0 {
		writeError(w, 400, "different source and destination stores and at least one line are required")
		return
	}
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start transfer")
		return
	}
	defer tx.Rollback(r.Context())
	transactionID, err := insertTransaction(r, tx, "transfer", &body.SourceStoreID, &body.DestinationStoreID, nil, nil, body.Remarks)
	if err != nil {
		writeError(w, 500, "could not create transfer")
		return
	}
	for _, line := range body.Lines {
		var available float64
		var productID string
		err := tx.QueryRow(r.Context(),
			`SELECT b.quantity::float8,cb.product_id::text FROM consumable_balances b
			 JOIN consumable_batches cb ON cb.id=b.batch_id WHERE b.store_id=$1 AND b.batch_id=$2 FOR UPDATE`,
			body.SourceStoreID, line.BatchID).Scan(&available, &productID)
		if err != nil || line.Quantity <= 0 || available < line.Quantity {
			writeError(w, 409, "insufficient stock or invalid batch")
			return
		}
		if _, err := tx.Exec(r.Context(),
			`UPDATE consumable_balances SET quantity=quantity-$3,updated_at=now() WHERE store_id=$1 AND batch_id=$2`,
			body.SourceStoreID, line.BatchID, line.Quantity); err != nil {
			writeError(w, 500, "could not reduce source balance")
			return
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO consumable_balances(store_id,batch_id,quantity) VALUES($1,$2,$3)
			 ON CONFLICT(store_id,batch_id) DO UPDATE SET quantity=consumable_balances.quantity+EXCLUDED.quantity,updated_at=now()`,
			body.DestinationStoreID, line.BatchID, line.Quantity); err != nil {
			writeError(w, 500, "could not increase destination balance")
			return
		}
		batch := line.BatchID
		if err := insertLine(r, tx, transactionID, &productID, &batch, nil, line.Quantity, -line.Quantity, nil, &body.SourceStoreID, nil); err != nil {
			writeError(w, 500, "could not create transfer ledger line")
			return
		}
		if err := insertLine(r, tx, transactionID, &productID, &batch, nil, line.Quantity, line.Quantity, nil, nil, &body.DestinationStoreID); err != nil {
			writeError(w, 500, "could not create destination transfer ledger line")
			return
		}
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit transfer")
		return
	}
	writeJSON(w, 201, map[string]string{"transaction_id": transactionID})
}

func (h *Handler) Adjustment(w http.ResponseWriter, r *http.Request) {
	var body struct {
		StoreID string  `json:"store_id"`
		BatchID string  `json:"batch_id"`
		Delta   float64 `json:"delta"`
		Reason  string  `json:"reason"`
	}
	if err := decode(r, &body); err != nil || body.StoreID == "" || body.BatchID == "" || body.Delta == 0 || strings.TrimSpace(body.Reason) == "" {
		writeError(w, 400, "store_id, batch_id, non-zero delta, and reason are required")
		return
	}
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start adjustment")
		return
	}
	defer tx.Rollback(r.Context())
	var current float64
	var productID string
	err = tx.QueryRow(r.Context(),
		`SELECT b.quantity::float8,cb.product_id::text FROM consumable_balances b
		 JOIN consumable_batches cb ON cb.id=b.batch_id WHERE b.store_id=$1 AND b.batch_id=$2 FOR UPDATE`,
		body.StoreID, body.BatchID).Scan(&current, &productID)
	if err != nil || current+body.Delta < 0 {
		writeError(w, 409, "adjustment would cause negative stock or batch does not exist")
		return
	}
	if body.Delta > 0 {
		_, err = tx.Exec(r.Context(), `UPDATE consumable_balances SET quantity=quantity+$3,updated_at=now() WHERE store_id=$1 AND batch_id=$2`, body.StoreID, body.BatchID, body.Delta)
	} else {
		_, err = tx.Exec(r.Context(), `UPDATE consumable_balances SET quantity=quantity-$3,updated_at=now() WHERE store_id=$1 AND batch_id=$2`, body.StoreID, body.BatchID, -body.Delta)
	}
	if err != nil {
		writeError(w, 500, "could not update stock balance")
		return
	}
	source, destination := (*string)(nil), (*string)(nil)
	if body.Delta > 0 {
		destination = &body.StoreID
	} else {
		source = &body.StoreID
	}
	transactionID, err := insertTransaction(r, tx, "adjustment", source, destination, nil, nil, body.Reason)
	if err != nil {
		writeError(w, 500, "could not create adjustment transaction")
		return
	}
	batch := body.BatchID
	var sourceStore, destinationStore *string
	if body.Delta < 0 {
		sourceStore = &body.StoreID
	} else {
		destinationStore = &body.StoreID
	}
	if err := insertLine(r, tx, transactionID, &productID, &batch, nil, abs(body.Delta), body.Delta, nil, sourceStore, destinationStore); err != nil {
		writeError(w, 500, "could not create adjustment ledger line")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit adjustment")
		return
	}
	writeJSON(w, 201, map[string]string{"transaction_id": transactionID})
}

func (h *Handler) DeviceMovement(w http.ResponseWriter, r *http.Request) {
	var body struct {
		AssetIDs              []string `json:"asset_ids"`
		MovementTypeID        *string  `json:"movement_type_id"`
		SourceStoreID         *string  `json:"source_store_id"`
		DestinationStoreID    *string  `json:"destination_store_id"`
		DestinationEmployeeID *string  `json:"destination_employee_id"`
		DestinationLocation   string   `json:"destination_location"`
		TicketNumber          string   `json:"ticket_number"`
		Remarks               string   `json:"remarks"`
		ReturnToStore         bool     `json:"return_to_store"`
	}
	if err := decode(r, &body); err != nil || len(body.AssetIDs) == 0 {
		writeError(w, 400, "at least one asset is required")
		return
	}
	if !body.ReturnToStore && body.DestinationStoreID == nil && body.DestinationEmployeeID == nil && body.DestinationLocation == "" {
		writeError(w, 400, "a destination store, employee, or location is required")
		return
	}
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start device movement")
		return
	}
	defer tx.Rollback(r.Context())
	kind := "device_movement"
	if body.ReturnToStore {
		kind = "return"
	}
	transactionID, err := insertTransaction(r, tx, kind, body.SourceStoreID, body.DestinationStoreID, body.DestinationEmployeeID, nil, body.Remarks)
	if err != nil {
		writeError(w, 500, "could not create movement transaction")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	for _, assetID := range body.AssetIDs {
		var fromEmployee, fromLocation, statusCode *string
		var fromStore *string
		err := tx.QueryRow(r.Context(),
			`SELECT a.store_id::text,a.employee_id::text,a.location,ds.code
			 FROM serialized_assets a LEFT JOIN device_statuses ds ON ds.id=a.status_id
			 WHERE a.id=$1::uuid AND a.deleted_at IS NULL FOR UPDATE OF a`,
			assetID).Scan(&fromStore, &fromEmployee, &fromLocation, &statusCode)
		if err != nil {
			writeError(w, 404, "asset not found")
			return
		}
		if body.SourceStoreID != nil && fromStore != nil && *body.SourceStoreID != *fromStore {
			writeError(w, 409, "asset is not currently held by the selected source store")
			return
		}
		if statusCode != nil && (*statusCode == "DISPOSED" || *statusCode == "MISSING") {
			writeError(w, 409, "disposed or missing asset cannot be moved")
			return
		}
		nextStore, nextEmployee := fromStore, fromEmployee
		if body.ReturnToStore {
			nextStore = body.DestinationStoreID
			if nextStore == nil {
				nextStore = body.SourceStoreID
			}
			if nextStore == nil {
				writeError(w, 400, "return_to_store needs a destination store")
				return
			}
			nextEmployee = nil
		} else if body.DestinationEmployeeID != nil {
			nextStore = nil
			nextEmployee = body.DestinationEmployeeID
		} else if body.DestinationStoreID != nil {
			nextStore = body.DestinationStoreID
			nextEmployee = nil
		}
		statusCodeNext := "ASSIGNED"
		if nextEmployee == nil && nextStore != nil {
			statusCodeNext = "IN_STORE"
		} else if nextEmployee == nil && statusCode != nil {
			statusCodeNext = *statusCode
		}
		var nextStatus string
		if err := tx.QueryRow(r.Context(), `SELECT id::text FROM device_statuses WHERE code=$1 AND active`, statusCodeNext).Scan(&nextStatus); err != nil {
			writeError(w, 500, "required device status lookup is missing")
			return
		}
		if _, err := tx.Exec(r.Context(),
			`UPDATE serialized_assets
			 SET store_id=$2,employee_id=$3,
			     location=CASE WHEN $4 THEN NULL WHEN $5<>'' THEN $5 ELSE location END,
			     status_id=$6,updated_at=now()
			 WHERE id=$1::uuid`,
			assetID, nextStore, nextEmployee, body.ReturnToStore, body.DestinationLocation, nextStatus); err != nil {
			writeError(w, 500, "could not update asset assignment")
			return
		}
		if fromStore != nil && nextStore != nil && *fromStore != *nextStore {
			for _, movement := range []struct {
				delta               float64
				source, destination *string
			}{{-1, fromStore, nil}, {1, nil, nextStore}} {
				if err := insertLine(r, tx, transactionID, nil, nil, &assetID, 1, movement.delta, nil, movement.source, movement.destination); err != nil {
					writeError(w, 500, "could not record device movement ledger")
					return
				}
			}
		} else {
			delta := 0.0
			var sourceStore, destinationStore *string
			if fromStore != nil && nextStore == nil {
				delta = -1
				sourceStore = fromStore
			} else if fromStore == nil && nextStore != nil {
				delta = 1
				destinationStore = nextStore
			}
			if err := insertLine(r, tx, transactionID, nil, nil, &assetID, 1, delta, nil, sourceStore, destinationStore); err != nil {
				writeError(w, 500, "could not record device movement line")
				return
			}
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO device_movements(transaction_id,asset_id,movement_type_id,source_employee_id,destination_employee_id,source_location,destination_location,ticket_number)
			 VALUES($1,$2,$3,$4,$5,$6,$7,$8)`,
			transactionID, assetID, body.MovementTypeID, fromEmployee, nextEmployee, fromLocation, body.DestinationLocation, body.TicketNumber); err != nil {
			writeError(w, 500, "could not record movement details")
			return
		}
	}
	_, _ = tx.Exec(r.Context(), `UPDATE stock_transactions SET processed_by=$2 WHERE id=$1`, transactionID, session.UserID)
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit device movement")
		return
	}
	writeJSON(w, 201, map[string]string{"transaction_id": transactionID})
}

func (h *Handler) Dispose(w http.ResponseWriter, r *http.Request) {
	var body struct {
		AssetID      string `json:"asset_id"`
		Reason       string `json:"reason"`
		DisposalDate string `json:"disposal_date"`
	}
	if err := decode(r, &body); err != nil || body.AssetID == "" || strings.TrimSpace(body.Reason) == "" {
		writeError(w, 400, "asset_id and reason are required")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start disposal")
		return
	}
	defer tx.Rollback(r.Context())
	var storeID, employeeID *string
	if err := tx.QueryRow(r.Context(),
		`SELECT store_id::text,employee_id::text FROM serialized_assets WHERE id=$1::uuid AND deleted_at IS NULL FOR UPDATE`,
		body.AssetID).Scan(&storeID, &employeeID); err != nil {
		writeError(w, 404, "asset not found")
		return
	}
	var disposedStatus string
	if err := tx.QueryRow(r.Context(), `SELECT id::text FROM device_statuses WHERE code='DISPOSED'`).Scan(&disposedStatus); err != nil {
		writeError(w, 500, "disposed status is not configured")
		return
	}
	transactionID, err := insertTransaction(r, tx, "disposal", storeID, nil, employeeID, nil, body.Reason)
	if err != nil {
		writeError(w, 500, "could not create disposal transaction")
		return
	}
	assetID := body.AssetID
	if err := insertLine(r, tx, transactionID, nil, nil, &assetID, 1, -1, nil, storeID, nil); err != nil {
		writeError(w, 500, "could not record disposal ledger")
		return
	}
	if _, err := tx.Exec(r.Context(),
		`UPDATE serialized_assets SET store_id=NULL,employee_id=NULL,status_id=$2,updated_at=now() WHERE id=$1::uuid`,
		body.AssetID, disposedStatus); err != nil {
		writeError(w, 500, "could not update disposed asset")
		return
	}
	if body.DisposalDate == "" {
		body.DisposalDate = time.Now().Format("2006-01-02")
	}
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO device_disposals(asset_id,disposal_date,reason,approved_by,approved_at,transaction_id,created_by)
		 VALUES($1::uuid,$2,$3,$4,now(),$5,$4)`,
		body.AssetID, body.DisposalDate, body.Reason, session.UserID, transactionID); err != nil {
		writeError(w, 400, "could not record disposal")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit disposal")
		return
	}
	writeJSON(w, 201, map[string]string{"transaction_id": transactionID})
}

func (h *Handler) Requests(w http.ResponseWriter, r *http.Request) {
	if r.Method == http.MethodGet {
		items, err := queryMaps(r.Context(), h.pool,
			`SELECT id::text,request_number,request_date,status,purpose,notes,created_at FROM purchase_requests ORDER BY created_at DESC LIMIT 500`)
		if err != nil {
			writeError(w, 500, "could not load purchase requests")
			return
		}
		writeJSON(w, 200, map[string]any{"items": items})
		return
	}
	var body struct {
		RequestedBy string `json:"requested_by"`
		Purpose     string `json:"purpose"`
		Notes       string `json:"notes"`
		Lines       []struct {
			DeviceModelID       *string `json:"device_model_id"`
			ConsumableProductID *string `json:"consumable_product_id"`
			Description         string  `json:"description"`
			Quantity            float64 `json:"quantity"`
			EstimatedPrice      float64 `json:"estimated_unit_price"`
		} `json:"lines"`
	}
	if err := decode(r, &body); err != nil || len(body.Lines) == 0 {
		writeError(w, 400, "at least one requested item is required")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start request")
		return
	}
	defer tx.Rollback(r.Context())
	var requestID, number string
	if err := tx.QueryRow(r.Context(),
		`SELECT 'PR-'||to_char(now(),'YYYY')||'-'||lpad(nextval('document_number_seq')::text,6,'0')`).Scan(&number); err != nil {
		writeError(w, 500, "could not number request")
		return
	}
	var requestedBy *string
	if body.RequestedBy != "" {
		requestedBy = &body.RequestedBy
	}
	if err := tx.QueryRow(r.Context(),
		`INSERT INTO purchase_requests(request_number,requested_by,purpose,notes,created_by)
		 VALUES($1,$2,$3,$4,$5) RETURNING id::text`,
		number, requestedBy, body.Purpose, body.Notes, session.UserID).Scan(&requestID); err != nil {
		writeError(w, 400, "could not create purchase request")
		return
	}
	for _, line := range body.Lines {
		if line.Quantity <= 0 || (line.DeviceModelID == nil) == (line.ConsumableProductID == nil) {
			writeError(w, 400, "each request line needs one item type and a positive quantity")
			return
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO purchase_request_items(request_id,device_model_id,consumable_product_id,description,requested_quantity,estimated_unit_price)
			 VALUES($1,$2,$3,$4,$5,NULLIF($6,0))`,
			requestID, line.DeviceModelID, line.ConsumableProductID, line.Description, line.Quantity, line.EstimatedPrice); err != nil {
			writeError(w, 400, "could not add request item")
			return
		}
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not save purchase request")
		return
	}
	writeJSON(w, 201, map[string]string{"id": requestID, "request_number": number})
}

func (h *Handler) RequestAction(w http.ResponseWriter, r *http.Request) {
	parts := strings.Split(strings.Trim(r.URL.Path, "/"), "/")
	if len(parts) != 5 {
		writeError(w, 404, "request action not found")
		return
	}
	id, action := parts[3], parts[4]
	session, _ := auth.SessionFromContext(r.Context())
	var status string
	switch action {
	case "submit":
		status = "submitted"
	case "approve":
		status = "approved"
	case "reject":
		status = "rejected"
	default:
		writeError(w, 404, "request action not found")
		return
	}
	command, err := h.pool.Exec(r.Context(),
		`UPDATE purchase_requests SET status=$2,approved_by=CASE WHEN $2='approved' THEN $3::uuid ELSE approved_by END,
		 approved_at=CASE WHEN $2='approved' THEN now() ELSE approved_at END,updated_at=now()
		 WHERE id=$1::uuid AND (($2='submitted' AND status='draft') OR ($2 IN ('approved','rejected') AND status='submitted'))`,
		id, status, session.UserID)
	if err != nil || command.RowsAffected() != 1 {
		writeError(w, 409, "request not found or invalid status transition")
		return
	}
	writeJSON(w, 200, map[string]string{"id": id, "status": status})
}

func (h *Handler) Orders(w http.ResponseWriter, r *http.Request) {
	if r.Method == http.MethodGet {
		items, err := queryMaps(r.Context(), h.pool,
			`SELECT po.id::text,po.po_number,po.order_date,po.expected_delivery_date,po.status,
			        v.name_en vendor_name,s.name_en store_name,
			        COALESCE(sum(poi.ordered_quantity*poi.unit_price),0)::float8 total_amount
			 FROM purchase_orders po JOIN vendors v ON v.id=po.vendor_id JOIN stores s ON s.id=po.store_id
			 LEFT JOIN purchase_order_items poi ON poi.purchase_order_id=po.id
			 GROUP BY po.id,v.name_en,s.name_en ORDER BY po.created_at DESC LIMIT 500`)
		if err != nil {
			writeError(w, 500, "could not load purchase orders")
			return
		}
		writeJSON(w, 200, map[string]any{"items": items})
		return
	}
	var body struct {
		RequestID *string `json:"request_id"`
		VendorID  string  `json:"vendor_id"`
		StoreID   string  `json:"store_id"`
		Expected  *string `json:"expected_delivery_date"`
		Notes     string  `json:"notes"`
		Lines     []struct {
			RequestItemID       *string `json:"request_item_id"`
			DeviceModelID       *string `json:"device_model_id"`
			ConsumableProductID *string `json:"consumable_product_id"`
			Quantity            float64 `json:"quantity"`
			UnitPrice           float64 `json:"unit_price"`
		} `json:"lines"`
	}
	if err := decode(r, &body); err != nil || body.VendorID == "" || body.StoreID == "" || len(body.Lines) == 0 {
		writeError(w, 400, "vendor, store, and at least one order line are required")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start purchase order")
		return
	}
	defer tx.Rollback(r.Context())
	var number, orderID string
	_ = tx.QueryRow(r.Context(), `SELECT 'PO-'||to_char(now(),'YYYY')||'-'||lpad(nextval('document_number_seq')::text,6,'0')`).Scan(&number)
	if err := tx.QueryRow(r.Context(),
		`INSERT INTO purchase_orders(po_number,request_id,vendor_id,store_id,expected_delivery_date,notes,created_by)
		 VALUES($1,$2,$3,$4,$5,$6,$7) RETURNING id::text`,
		number, body.RequestID, body.VendorID, body.StoreID, body.Expected, body.Notes, session.UserID).Scan(&orderID); err != nil {
		writeError(w, 400, "could not create purchase order")
		return
	}
	for _, line := range body.Lines {
		if line.Quantity <= 0 || line.UnitPrice < 0 || (line.DeviceModelID == nil) == (line.ConsumableProductID == nil) {
			writeError(w, 400, "each order line needs exactly one item type, positive quantity, and non-negative price")
			return
		}
		if _, err := tx.Exec(r.Context(),
			`INSERT INTO purchase_order_items(purchase_order_id,request_item_id,device_model_id,consumable_product_id,ordered_quantity,unit_price)
			 VALUES($1,$2,$3,$4,$5,$6)`,
			orderID, line.RequestItemID, line.DeviceModelID, line.ConsumableProductID, line.Quantity, line.UnitPrice); err != nil {
			writeError(w, 400, "could not add order line")
			return
		}
	}
	if body.RequestID != nil {
		_, _ = tx.Exec(r.Context(), `UPDATE purchase_requests SET status='ordered',updated_at=now() WHERE id=$1 AND status='approved'`, *body.RequestID)
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not save purchase order")
		return
	}
	writeJSON(w, 201, map[string]string{"id": orderID, "po_number": number})
}

func (h *Handler) OrderItems(w http.ResponseWriter, r *http.Request) {
	orderID := r.URL.Query().Get("order_id")
	if orderID == "" {
		writeError(w, 400, "order_id is required")
		return
	}
	items, err := queryMaps(r.Context(), h.pool,
		`SELECT poi.id::text,poi.ordered_quantity::float8,poi.unit_price::float8,
		        COALESCE(dm.model_name,cp.name,poi.description) item_name,
		        CASE WHEN poi.device_model_id IS NULL THEN 'consumable' ELSE 'device' END item_type,
		        poi.ordered_quantity-COALESCE(sum(gl.quantity),0) outstanding_quantity
		 FROM purchase_order_items poi
		 LEFT JOIN device_models dm ON dm.id=poi.device_model_id
		 LEFT JOIN consumable_products cp ON cp.id=poi.consumable_product_id
		 LEFT JOIN goods_receipt_lines gl ON gl.purchase_order_item_id=poi.id
		 WHERE poi.purchase_order_id=$1::uuid
		 GROUP BY poi.id,dm.model_name,cp.name ORDER BY item_name`, orderID)
	if err != nil {
		writeError(w, 500, "could not load order items")
		return
	}
	writeJSON(w, 200, map[string]any{"items": items})
}

func (h *Handler) Receive(w http.ResponseWriter, r *http.Request) {
	var body struct {
		PurchaseOrderID string `json:"purchase_order_id"`
		DeliveryNote    string `json:"delivery_note"`
		Notes           string `json:"notes"`
		Lines           []struct {
			OrderItemID string   `json:"purchase_order_item_id"`
			Quantity    float64  `json:"quantity"`
			Serials     []string `json:"serial_numbers"`
		} `json:"lines"`
	}
	if err := decode(r, &body); err != nil || body.PurchaseOrderID == "" || len(body.Lines) == 0 {
		writeError(w, 400, "purchase_order_id and at least one receipt line are required")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start goods receipt")
		return
	}
	defer tx.Rollback(r.Context())
	var storeID string
	if err := tx.QueryRow(r.Context(), `SELECT store_id::text FROM purchase_orders WHERE id=$1::uuid AND status IN ('issued','partially_received') FOR UPDATE`, body.PurchaseOrderID).Scan(&storeID); err != nil {
		writeError(w, 409, "purchase order is not open for receipt")
		return
	}
	var receiptNo string
	_ = tx.QueryRow(r.Context(), `SELECT 'GR-'||to_char(now(),'YYYY')||'-'||lpad(nextval('document_number_seq')::text,6,'0')`).Scan(&receiptNo)
	var receiptID string
	if err := tx.QueryRow(r.Context(),
		`INSERT INTO goods_receipts(receipt_number,purchase_order_id,delivery_note,notes,received_by)
		 VALUES($1,$2,$3,$4,$5) RETURNING id::text`,
		receiptNo, body.PurchaseOrderID, body.DeliveryNote, body.Notes, session.UserID).Scan(&receiptID); err != nil {
		writeError(w, 500, "could not create goods receipt")
		return
	}
	transactionID, err := insertTransaction(r, tx, "purchase_receipt", nil, &storeID, nil, nil, body.Notes)
	if err != nil {
		writeError(w, 500, "could not create receipt transaction")
		return
	}
	_, _ = tx.Exec(r.Context(), `UPDATE stock_transactions SET reference_document=$2,processed_by=$3 WHERE id=$1`, transactionID, receiptNo, session.UserID)
	for _, line := range body.Lines {
		var productID, modelID *string
		var ordered, alreadyReceived float64
		err := tx.QueryRow(r.Context(),
			`SELECT consumable_product_id::text,device_model_id::text,ordered_quantity::float8,
			 COALESCE((SELECT sum(grl.quantity) FROM goods_receipt_lines grl WHERE grl.purchase_order_item_id=poi.id),0)::float8
			 FROM purchase_order_items poi WHERE poi.id=$1::uuid AND poi.purchase_order_id=$2::uuid FOR UPDATE`,
			line.OrderItemID, body.PurchaseOrderID).Scan(&productID, &modelID, &ordered, &alreadyReceived)
		if err != nil || line.Quantity <= 0 || alreadyReceived+line.Quantity > ordered {
			writeError(w, 409, "receipt exceeds outstanding ordered quantity or line is invalid")
			return
		}
		var batchID, assetID *string
		if productID != nil {
			if err := tx.QueryRow(r.Context(),
				`INSERT INTO consumable_batches(product_id,vendor_id,received_at,unit_cost)
				 SELECT $1,po.vendor_id,CURRENT_DATE,poi.unit_price FROM purchase_orders po
				 JOIN purchase_order_items poi ON poi.purchase_order_id=po.id WHERE poi.id=$2
				 RETURNING id::text`, *productID, line.OrderItemID).Scan(&batchID); err != nil {
				writeError(w, 500, "could not create received stock batch")
				return
			}
			if _, err := tx.Exec(r.Context(),
				`INSERT INTO goods_receipt_lines(goods_receipt_id,purchase_order_item_id,quantity,product_batch_id) VALUES($1,$2,$3,$4)`,
				receiptID, line.OrderItemID, line.Quantity, *batchID); err != nil {
				writeError(w, 500, "could not record receipt line")
				return
			}
			if _, err := tx.Exec(r.Context(), `INSERT INTO consumable_balances(store_id,batch_id,quantity) VALUES($1,$2,$3)`, storeID, *batchID, line.Quantity); err != nil {
				writeError(w, 500, "could not update stock balance")
				return
			}
			if err := insertLine(r, tx, transactionID, productID, batchID, nil, line.Quantity, line.Quantity, nil, nil, &storeID); err != nil {
				writeError(w, 500, "could not record receipt ledger")
				return
			}
		} else {
			if line.Quantity != float64(len(line.Serials)) || len(line.Serials) == 0 {
				writeError(w, 400, "serialized device receipt needs one serial number per unit")
				return
			}
			for _, serial := range line.Serials {
				var asset string
				err := tx.QueryRow(r.Context(),
					`INSERT INTO serialized_assets(device_name,model_id,serial_number,store_id, purchase_date)
					 SELECT COALESCE(dm.model_name,'Device'),$1,$2,$3,CURRENT_DATE
					 FROM device_models dm WHERE dm.id=$1 RETURNING id::text`, *modelID, serial, storeID).Scan(&asset)
				if err != nil {
					writeError(w, 400, "could not register received asset; verify model and unique serial")
					return
				}
				assetID = &asset
				if _, err := tx.Exec(r.Context(), `INSERT INTO goods_receipt_lines(goods_receipt_id,purchase_order_item_id,quantity,asset_id) VALUES($1,$2,1,$3)`, receiptID, line.OrderItemID, asset); err != nil {
					writeError(w, 500, "could not record received asset")
					return
				}
				if err := insertLine(r, tx, transactionID, nil, nil, assetID, 1, 1, nil, nil, &storeID); err != nil {
					writeError(w, 500, "could not record asset receipt ledger")
					return
				}
			}
		}
	}
	var remaining int
	if err := tx.QueryRow(r.Context(),
		`SELECT count(*) FROM purchase_order_items poi WHERE poi.purchase_order_id=$1::uuid
		 AND poi.ordered_quantity > COALESCE((SELECT sum(gl.quantity) FROM goods_receipt_lines gl WHERE gl.purchase_order_item_id=poi.id),0)`,
		body.PurchaseOrderID).Scan(&remaining); err != nil {
		writeError(w, 500, "could not calculate outstanding order quantity")
		return
	}
	newStatus := "received"
	if remaining > 0 {
		newStatus = "partially_received"
	}
	if _, err := tx.Exec(r.Context(), `UPDATE purchase_orders SET status=$2,updated_at=now() WHERE id=$1`, body.PurchaseOrderID, newStatus); err != nil {
		writeError(w, 500, "could not update purchase order")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not commit receipt")
		return
	}
	writeJSON(w, 201, map[string]string{"receipt_id": receiptID, "receipt_number": receiptNo, "transaction_id": transactionID, "status": newStatus})
}

func (h *Handler) Transactions(w http.ResponseWriter, r *http.Request) {
	start := r.URL.Query().Get("start")
	end := r.URL.Query().Get("end")
	typeFilter := r.URL.Query().Get("type")
	limit := parseLimit(r.URL.Query().Get("limit"))
	items, err := queryMaps(r.Context(), h.pool,
		`SELECT t.id::text,t.transaction_number,t.transaction_type,t.transaction_date,t.reference_document,t.remarks,
		        COALESCE(ss.name_en,'') source_store,COALESCE(ds.name_en,'') destination_store,
		        COALESCE(e.name_en,e.name_ar,'') employee_name,
		        COALESCE(sum(l.quantity),0)::float8 total_quantity
		 FROM stock_transactions t LEFT JOIN stores ss ON ss.id=t.source_store_id
		 LEFT JOIN stores ds ON ds.id=t.destination_store_id LEFT JOIN employees e ON e.id=t.employee_id
		 LEFT JOIN stock_transaction_lines l ON l.transaction_id=t.id
		 WHERE ($1='' OR t.transaction_date >= $1::date) AND ($2='' OR t.transaction_date < ($2::date+interval '1 day'))
		   AND ($3='' OR t.transaction_type=$3) AND t.status='posted'
		 GROUP BY t.id,ss.name_en,ds.name_en,e.name_en,e.name_ar
		 ORDER BY t.transaction_date DESC LIMIT $4`, start, end, typeFilter, limit)
	if err != nil {
		writeError(w, 400, "could not load transaction report")
		return
	}
	if strings.EqualFold(r.URL.Query().Get("format"), "csv") {
		writeCSV(w, items)
		return
	}
	writeJSON(w, 200, map[string]any{"items": items})
}

func (h *Handler) StockReport(w http.ResponseWriter, r *http.Request) {
	items, err := queryMaps(r.Context(), h.pool,
		`SELECT 'consumable' item_type,p.id::text item_id,p.name item_name,s.name_en store_name,
		        sum(b.quantity)::float8 quantity,p.unit_of_measure
		 FROM consumable_balances b JOIN consumable_batches cb ON cb.id=b.batch_id
		 JOIN consumable_products p ON p.id=cb.product_id JOIN stores s ON s.id=b.store_id
		 GROUP BY p.id,p.name,s.name_en,p.unit_of_measure
		 UNION ALL
		 SELECT 'device',a.id::text,a.device_name,COALESCE(s.name_en,'Assigned'),1::float8,'asset'
		 FROM serialized_assets a LEFT JOIN stores s ON s.id=a.store_id WHERE a.deleted_at IS NULL
		 ORDER BY item_name LIMIT 2000`)
	if err != nil {
		writeError(w, 500, "could not load stock report")
		return
	}
	if strings.EqualFold(r.URL.Query().Get("format"), "csv") {
		writeCSV(w, items)
		return
	}
	writeJSON(w, 200, map[string]any{"items": items})
}

func (h *Handler) Models(w http.ResponseWriter, r *http.Request) {
	if r.Method == http.MethodGet {
		items, err := queryMaps(r.Context(), h.pool,
			`SELECT m.id::text,m.model_name,m.description,m.price::float8,m.end_of_life,
			        COALESCE(man.name,'') manufacturer_name,COALESCE(dt.name_en,'') device_type
			 FROM device_models m LEFT JOIN manufacturers man ON man.id=m.manufacturer_id
			 LEFT JOIN device_types dt ON dt.id=m.device_type_id WHERE m.deleted_at IS NULL ORDER BY m.model_name`)
		if err != nil {
			writeError(w, 500, "could not load models")
			return
		}
		writeJSON(w, 200, map[string]any{"items": items})
		return
	}
	var body struct {
		ModelName      string   `json:"model_name"`
		ManufacturerID *string  `json:"manufacturer_id"`
		DeviceTypeID   *string  `json:"device_type_id"`
		Description    string   `json:"description"`
		Price          *float64 `json:"price"`
		EndOfLife      *string  `json:"end_of_life"`
	}
	if err := decode(r, &body); err != nil || strings.TrimSpace(body.ModelName) == "" {
		writeError(w, 400, "model_name is required")
		return
	}
	var id string
	if err := h.pool.QueryRow(r.Context(),
		`INSERT INTO device_models(model_name,manufacturer_id,device_type_id,description,price,end_of_life)
		 VALUES($1,$2,$3,$4,$5,$6) RETURNING id::text`,
		body.ModelName, body.ManufacturerID, body.DeviceTypeID, body.Description, body.Price, body.EndOfLife).Scan(&id); err != nil {
		writeError(w, 400, "could not create device model")
		return
	}
	writeJSON(w, 201, map[string]string{"id": id})
}

func (h *Handler) Users(w http.ResponseWriter, r *http.Request) {
	if r.Method == http.MethodGet {
		items, err := queryMaps(r.Context(), h.pool,
			`SELECT u.id::text,u.username,u.active,u.last_login_at,
			        COALESCE(e.name_en,e.name_ar,'') employee_name,
			        COALESCE(string_agg(role.name,', ' ORDER BY role.name),'') roles
			 FROM users u LEFT JOIN employees e ON e.id=u.employee_id
			 LEFT JOIN user_roles ur ON ur.user_id=u.id LEFT JOIN roles role ON role.id=ur.role_id
			 WHERE u.deleted_at IS NULL GROUP BY u.id,e.name_en,e.name_ar ORDER BY u.username`)
		if err != nil {
			writeError(w, 500, "could not load users")
			return
		}
		writeJSON(w, 200, map[string]any{"items": items})
		return
	}
	var body struct {
		Username   string  `json:"username"`
		Password   string  `json:"password"`
		EmployeeID *string `json:"employee_id"`
		RoleID     string  `json:"role_id"`
	}
	if err := decode(r, &body); err != nil || strings.TrimSpace(body.Username) == "" || len(body.Password) < 8 || body.RoleID == "" {
		writeError(w, 400, "username, password of at least 8 characters, and role_id are required")
		return
	}
	hash, err := auth.HashPassword(body.Password)
	if err != nil {
		writeError(w, 500, "could not hash password")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start user creation")
		return
	}
	defer tx.Rollback(r.Context())
	var id string
	if err := tx.QueryRow(r.Context(),
		`INSERT INTO users(username,password_hash,employee_id) VALUES($1,$2,$3) RETURNING id::text`,
		strings.TrimSpace(body.Username), hash, body.EmployeeID).Scan(&id); err != nil {
		writeError(w, 409, "username already exists or employee is invalid")
		return
	}
	if _, err := tx.Exec(r.Context(), `INSERT INTO user_roles(user_id,role_id) VALUES($1,$2::uuid)`, id, body.RoleID); err != nil {
		writeError(w, 400, "role not found")
		return
	}
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO audit_events(actor_user_id,action,entity_type,entity_id,details)
		 VALUES($1::uuid,'created','user',$2::uuid,jsonb_build_object('username',$3::text,'role_id',$4::text))`,
		session.UserID, id, strings.TrimSpace(body.Username), body.RoleID); err != nil {
		slog.Error("failed to audit user creation", "error", err, "user_id", id)
		writeError(w, 500, "could not audit user creation")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not save user")
		return
	}
	writeJSON(w, 201, map[string]string{"id": id})
}

func (h *Handler) UserStatus(w http.ResponseWriter, r *http.Request) {
	parts := strings.Split(strings.Trim(r.URL.Path, "/"), "/")
	if len(parts) != 4 {
		writeError(w, 404, "user route not found")
		return
	}
	var body struct {
		Active bool `json:"active"`
	}
	if err := decode(r, &body); err != nil {
		writeError(w, 400, "invalid JSON")
		return
	}
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start user update")
		return
	}
	defer tx.Rollback(r.Context())
	command, err := tx.Exec(r.Context(),
		`UPDATE users SET active=$2,updated_at=now() WHERE id=$1::uuid AND deleted_at IS NULL`,
		parts[3], body.Active)
	if err != nil {
		slog.Error("failed to update user status", "error", err, "user_id", parts[3])
		writeError(w, 500, "could not update user")
		return
	}
	if command.RowsAffected() != 1 {
		writeError(w, 404, "user not found")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO audit_events(actor_user_id,action,entity_type,entity_id,details)
		 VALUES($1::uuid,'status_changed','user',$2::uuid,jsonb_build_object('active',$3::boolean))`,
		session.UserID, parts[3], body.Active); err != nil {
		slog.Error("failed to audit user status change", "error", err, "user_id", parts[3])
		writeError(w, 500, "could not audit user update")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not save user update")
		return
	}
	writeJSON(w, 200, map[string]bool{"active": body.Active})
}

func (h *Handler) Roles(w http.ResponseWriter, r *http.Request) {
	items, err := queryMaps(r.Context(), h.pool,
		`SELECT r.id::text,r.code,r.name,r.description,r.active,
		        COALESCE(string_agg(p.code,', ' ORDER BY p.code),'') permissions
		 FROM roles r LEFT JOIN role_permissions rp ON rp.role_id=r.id
		 LEFT JOIN permissions p ON p.id=rp.permission_id
		 WHERE r.active GROUP BY r.id ORDER BY r.name`)
	if err != nil {
		writeError(w, 500, "could not load roles")
		return
	}
	writeJSON(w, 200, map[string]any{"items": items})
}

func (h *Handler) Audit(w http.ResponseWriter, r *http.Request) {
	items, err := queryMaps(r.Context(), h.pool,
		`SELECT a.id::text,a.action,a.entity_type,a.entity_id::text,a.details,a.created_at,
		        COALESCE(u.username,'system') actor
		 FROM audit_events a LEFT JOIN users u ON u.id=a.actor_user_id
		 ORDER BY a.created_at DESC LIMIT 500`)
	if err != nil {
		writeError(w, 500, "could not load audit history")
		return
	}
	writeJSON(w, 200, map[string]any{"items": items})
}

func (h *Handler) Verify(w http.ResponseWriter, r *http.Request) {
	var body struct {
		StoreID string `json:"store_id"`
		Notes   string `json:"notes"`
	}
	if err := decode(r, &body); err != nil || body.StoreID == "" {
		writeError(w, 400, "store_id is required")
		return
	}
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start verification")
		return
	}
	defer tx.Rollback(r.Context())
	var number, sessionID string
	_ = tx.QueryRow(r.Context(), `SELECT 'INV-'||to_char(now(),'YYYY')||'-'||lpad(nextval('document_number_seq')::text,6,'0')`).Scan(&number)
	if err := tx.QueryRow(r.Context(),
		`INSERT INTO inventory_verification_sessions(session_number,store_id,created_by,notes)
		 VALUES($1,$2,$3,$4) RETURNING id::text`, number, body.StoreID, session.UserID, body.Notes).Scan(&sessionID); err != nil {
		writeError(w, 400, "could not create verification session")
		return
	}
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO inventory_verification_lines(session_id,product_id,batch_id,expected_quantity)
		 SELECT $1,p.id,cb.id,b.quantity FROM consumable_balances b
		 JOIN consumable_batches cb ON cb.id=b.batch_id JOIN consumable_products p ON p.id=cb.product_id WHERE b.store_id=$2`,
		sessionID, body.StoreID); err != nil {
		writeError(w, 500, "could not snapshot consumable stock")
		return
	}
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO inventory_verification_lines(session_id,asset_id,expected_quantity)
		 SELECT $1,a.id,1 FROM serialized_assets a WHERE a.store_id=$2 AND a.deleted_at IS NULL`,
		sessionID, body.StoreID); err != nil {
		writeError(w, 500, "could not snapshot device stock")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not save verification")
		return
	}
	writeJSON(w, 201, map[string]string{"id": sessionID, "session_number": number})
}

func (h *Handler) Verifications(w http.ResponseWriter, r *http.Request) {
	items, err := queryMaps(r.Context(), h.pool,
		`SELECT v.id::text,v.session_number,v.status,v.started_at,v.completed_at,
		        s.name_en store_name,COALESCE(count(l.id),0)::int line_count,
		        count(l.id) FILTER(WHERE l.counted_quantity IS NOT NULL AND l.counted_quantity<>l.expected_quantity)::int discrepancy_count
		 FROM inventory_verification_sessions v JOIN stores s ON s.id=v.store_id
		 LEFT JOIN inventory_verification_lines l ON l.session_id=v.id
		 GROUP BY v.id,s.name_en ORDER BY v.started_at DESC LIMIT 200`)
	if err != nil {
		writeError(w, 500, "could not load verification sessions")
		return
	}
	writeJSON(w, 200, map[string]any{"items": items})
}

func (h *Handler) VerificationLines(w http.ResponseWriter, r *http.Request) {
	parts := strings.Split(strings.Trim(r.URL.Path, "/"), "/")
	if len(parts) != 5 {
		writeError(w, 404, "verification route not found")
		return
	}
	sessionID := parts[3]
	if r.Method == http.MethodGet {
		items, err := queryMaps(r.Context(), h.pool,
			`SELECT l.id::text,l.expected_quantity::float8,l.counted_quantity::float8,l.notes,
			        COALESCE(p.name,a.device_name) item_name,
			        CASE WHEN l.asset_id IS NULL THEN 'consumable' ELSE 'device' END item_type
			 FROM inventory_verification_lines l LEFT JOIN consumable_products p ON p.id=l.product_id
			 LEFT JOIN serialized_assets a ON a.id=l.asset_id WHERE l.session_id=$1::uuid ORDER BY item_name`, sessionID)
		if err != nil {
			writeError(w, 500, "could not load verification lines")
			return
		}
		writeJSON(w, 200, map[string]any{"items": items})
		return
	}
	var body struct {
		Lines []struct {
			ID        string   `json:"id"`
			Counted   *float64 `json:"counted_quantity"`
			Notes     string   `json:"notes"`
			Condition *string  `json:"condition_id"`
		} `json:"lines"`
	}
	if err := decode(r, &body); err != nil || len(body.Lines) == 0 {
		writeError(w, 400, "verification lines are required")
		return
	}
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not update verification")
		return
	}
	defer tx.Rollback(r.Context())
	for _, line := range body.Lines {
		if line.Counted != nil && *line.Counted < 0 {
			writeError(w, 400, "counted quantity cannot be negative")
			return
		}
		command, err := tx.Exec(r.Context(),
			`UPDATE inventory_verification_lines l SET counted_quantity=$2,notes=$3,condition_id=$4
				 FROM inventory_verification_sessions v
				 WHERE l.id=$1::uuid AND l.session_id=$5::uuid AND v.id=l.session_id AND v.status IN ('in_progress','review')
				   AND ($2::numeric IS NULL OR l.asset_id IS NULL OR $2 IN (0,1))`,
			line.ID, line.Counted, line.Notes, line.Condition, sessionID)
		if err != nil || command.RowsAffected() != 1 {
			writeError(w, 400, "could not update verification line")
			return
		}
	}
	if _, err := tx.Exec(r.Context(), `UPDATE inventory_verification_sessions SET status='review',completed_at=now() WHERE id=$1::uuid AND status IN ('in_progress','review')`, sessionID); err != nil {
		writeError(w, 400, "could not update verification status")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not save verification")
		return
	}
	writeJSON(w, 200, map[string]string{"status": "review"})
}

func (h *Handler) ApproveVerification(w http.ResponseWriter, r *http.Request) {
	parts := strings.Split(strings.Trim(r.URL.Path, "/"), "/")
	sessionID := parts[3]
	session, _ := auth.SessionFromContext(r.Context())
	tx, err := h.pool.Begin(r.Context())
	if err != nil {
		writeError(w, 500, "could not start verification approval")
		return
	}
	defer tx.Rollback(r.Context())
	var uncounted int
	if err := tx.QueryRow(r.Context(),
		`SELECT count(*) FROM inventory_verification_lines WHERE session_id=$1::uuid AND counted_quantity IS NULL`,
		sessionID).Scan(&uncounted); err != nil {
		writeError(w, 500, "could not validate verification counts")
		return
	}
	if uncounted > 0 {
		writeError(w, 409, "all inventory lines must be counted before approval")
		return
	}
	var missingStatusID string
	if err := tx.QueryRow(r.Context(), `SELECT id::text FROM device_statuses WHERE code='MISSING' AND active`).Scan(&missingStatusID); err != nil {
		writeError(w, 500, "missing device status is not configured")
		return
	}
	var storeID string
	if err := tx.QueryRow(r.Context(),
		`UPDATE inventory_verification_sessions SET status='approved',approved_by=$2,approved_at=now()
		 WHERE id=$1::uuid AND status='review' RETURNING store_id::text`, sessionID, session.UserID).Scan(&storeID); err != nil {
		writeError(w, 409, "verification is not ready for approval")
		return
	}
	var transactionID string
	transactionID, err = insertTransaction(r, tx, "verification_adjustment", &storeID, &storeID, nil, nil, "Approved physical inventory adjustment")
	if err != nil {
		writeError(w, 500, "could not create verification adjustment")
		return
	}
	rows, err := tx.Query(r.Context(),
		`SELECT id::text,product_id::text,batch_id::text,asset_id::text,expected_quantity::float8,counted_quantity::float8,condition_id::text
		 FROM inventory_verification_lines WHERE session_id=$1::uuid AND counted_quantity IS NOT NULL`, sessionID)
	if err != nil {
		writeError(w, 500, "could not read verification differences")
		return
	}
	type discrepancy struct {
		lineID                           string
		product, batch, asset, condition *string
		expected, counted                float64
	}
	var lines []discrepancy
	for rows.Next() {
		var d discrepancy
		if err := rows.Scan(&d.lineID, &d.product, &d.batch, &d.asset, &d.expected, &d.counted, &d.condition); err != nil {
			rows.Close()
			writeError(w, 500, "could not read verification line")
			return
		}
		lines = append(lines, d)
	}
	rows.Close()
	for _, d := range lines {
		delta := d.counted - d.expected
		if d.asset != nil {
			var currentStore *string
			if err := tx.QueryRow(r.Context(), `SELECT store_id::text FROM serialized_assets WHERE id=$1 AND deleted_at IS NULL FOR UPDATE`, *d.asset).Scan(&currentStore); err != nil {
				writeError(w, 409, "asset changed during verification; restart count")
				return
			}
			if currentStore == nil || *currentStore != storeID {
				writeError(w, 409, "asset assignment changed during verification; restart count")
				return
			}
			if d.counted == 0 {
				if _, err := tx.Exec(r.Context(), `UPDATE serialized_assets SET store_id=NULL,employee_id=NULL,status_id=$3,updated_at=now() WHERE id=$1 AND store_id=$2`, *d.asset, storeID, missingStatusID); err != nil {
					writeError(w, 500, "could not update missing asset")
					return
				}
			}
			if d.condition != nil {
				if _, err := tx.Exec(r.Context(), `UPDATE serialized_assets SET condition_id=$2,updated_at=now() WHERE id=$1`, *d.asset, *d.condition); err != nil {
					writeError(w, 500, "could not update verified asset condition")
					return
				}
			}
			if delta != 0 {
				var sourceStore, destinationStore *string
				if delta < 0 {
					sourceStore = &storeID
				} else {
					destinationStore = &storeID
				}
				if err := insertLine(r, tx, transactionID, nil, nil, d.asset, 1, delta, nil, sourceStore, destinationStore); err != nil {
					writeError(w, 500, "could not record asset discrepancy")
					return
				}
			}
			continue
		}
		if delta == 0 {
			continue
		}
		if d.batch == nil || d.product == nil {
			continue
		}
		var current float64
		err := tx.QueryRow(r.Context(), `SELECT quantity::float8 FROM consumable_balances WHERE store_id=$1 AND batch_id=$2 FOR UPDATE`, storeID, *d.batch).Scan(&current)
		if err != nil {
			writeError(w, 409, "stock changed during verification; restart count")
			return
		}
		if math.Abs(current-d.expected) > 0.00005 {
			writeError(w, 409, "stock changed during verification; restart count")
			return
		}
		if d.counted < 0 {
			writeError(w, 400, "count cannot be negative")
			return
		}
		if _, err := tx.Exec(r.Context(), `UPDATE consumable_balances SET quantity=$3,updated_at=now() WHERE store_id=$1 AND batch_id=$2`, storeID, *d.batch, d.counted); err != nil {
			writeError(w, 500, "could not apply stock count")
			return
		}
		var sourceStore, destinationStore *string
		if delta < 0 {
			sourceStore = &storeID
		} else {
			destinationStore = &storeID
		}
		if err := insertLine(r, tx, transactionID, d.product, d.batch, nil, abs(delta), delta, nil, sourceStore, destinationStore); err != nil {
			writeError(w, 500, "could not record stock discrepancy")
			return
		}
	}
	if _, err := tx.Exec(r.Context(), `UPDATE inventory_verification_sessions SET status='posted' WHERE id=$1`, sessionID); err != nil {
		writeError(w, 500, "could not finalize verification")
		return
	}
	if err := tx.Commit(r.Context()); err != nil {
		writeError(w, 500, "could not post verification")
		return
	}
	writeJSON(w, 200, map[string]string{"status": "posted", "transaction_id": transactionID})
}

func insertTransaction(r *http.Request, tx pgx.Tx, kind string, source, destination, employee, purpose *string, remarks string) (string, error) {
	session, _ := auth.SessionFromContext(r.Context())
	var number, id string
	if err := tx.QueryRow(r.Context(), `SELECT 'TX-'||to_char(now(),'YYYY')||'-'||lpad(nextval('document_number_seq')::text,6,'0')`).Scan(&number); err != nil {
		slog.Error("could not generate stock transaction number", "error", err)
		return "", err
	}
	err := tx.QueryRow(r.Context(),
		`INSERT INTO stock_transactions(transaction_number,transaction_type,source_store_id,destination_store_id,employee_id,purpose_id,remarks,processed_by)
		 VALUES($1,$2,$3,$4,$5,$6,$7,$8) RETURNING id::text`,
		number, kind, source, destination, employee, purpose, remarks, session.UserID).Scan(&id)
	if err != nil {
		slog.Error("could not insert stock transaction", "error", err, "transaction_type", kind)
		return "", err
	}
	if _, err := tx.Exec(r.Context(),
		`INSERT INTO audit_events(actor_user_id,action,entity_type,entity_id,details)
		 VALUES($1::uuid,$2::text,'stock_transaction',$3::uuid,jsonb_build_object('transaction_number',$4::text,'transaction_type',$5::text))`,
		session.UserID, "posted", id, number, kind); err != nil {
		slog.Error("could not record stock transaction audit event", "error", err, "transaction_id", id)
		return "", err
	}
	return id, err
}

func insertLine(r *http.Request, tx pgx.Tx, transactionID string, product, batch, asset *string, quantity, quantityDelta float64, unitCost *float64, sourceStore, destinationStore *string) error {
	_, err := tx.Exec(r.Context(),
		`INSERT INTO stock_transaction_lines(transaction_id,product_id,batch_id,asset_id,quantity,unit_cost,quantity_delta,source_store_id,destination_store_id)
		 SELECT $1,$2,$3,$4,$5,$6,$7,$8,$9
		 FROM stock_transactions WHERE id=$1`,
		transactionID, product, batch, asset, quantity, unitCost, quantityDelta, sourceStore, destinationStore)
	return err
}

func queryMaps(ctx context.Context, pool *pgxpool.Pool, query string, args ...any) ([]map[string]any, error) {
	rows, err := pool.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	result := make([]map[string]any, 0)
	for rows.Next() {
		values, err := rows.Values()
		if err != nil {
			return nil, err
		}
		fields := rows.FieldDescriptions()
		item := make(map[string]any, len(fields))
		for i, field := range fields {
			item[string(field.Name)] = values[i]
		}
		result = append(result, item)
	}
	return result, rows.Err()
}

func writeCSV(w http.ResponseWriter, records []map[string]any) {
	w.Header().Set("Content-Type", "text/csv; charset=utf-8")
	w.Header().Set("Content-Disposition", `attachment; filename="report.csv"`)
	if len(records) == 0 {
		return
	}
	keys := make([]string, 0, len(records[0]))
	for key := range records[0] {
		keys = append(keys, key)
	}
	fmt.Fprintln(w, strings.Join(keys, ","))
	for _, record := range records {
		cells := make([]string, 0, len(keys))
		for _, key := range keys {
			value := strings.ReplaceAll(fmt.Sprint(record[key]), `"`, `""`)
			cells = append(cells, `"`+value+`"`)
		}
		fmt.Fprintln(w, strings.Join(cells, ","))
	}
}

func decode(r *http.Request, value any) error {
	defer r.Body.Close()
	return json.NewDecoder(io.LimitReader(r.Body, 1<<20)).Decode(value)
}

func writeJSON(w http.ResponseWriter, status int, value any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(value)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]string{"error": message})
}

func parseLimit(raw string) int {
	value, err := strconv.Atoi(raw)
	if err != nil || value < 1 {
		return 100
	}
	if value > 1000 {
		return 1000
	}
	return value
}

func abs(value float64) float64 {
	if value < 0 {
		return -value
	}
	return value
}
