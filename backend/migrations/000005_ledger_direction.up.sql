ALTER TABLE stock_transaction_lines
    ADD COLUMN quantity_delta NUMERIC(18,4) NOT NULL DEFAULT 0,
    ADD COLUMN source_store_id UUID REFERENCES stores(id) ON DELETE RESTRICT,
    ADD COLUMN destination_store_id UUID REFERENCES stores(id) ON DELETE RESTRICT;

UPDATE stock_transaction_lines l
SET source_store_id=CASE
        WHEN t.transaction_type IN ('issue','disposal','transfer') THEN t.source_store_id
        WHEN t.transaction_type='adjustment' AND t.source_store_id IS NOT NULL THEN t.source_store_id
        ELSE NULL
    END,
    destination_store_id=CASE
        WHEN t.transaction_type IN ('opening_balance','purchase_receipt','return') THEN t.destination_store_id
        WHEN t.transaction_type='adjustment' AND t.source_store_id IS NULL THEN t.destination_store_id
        WHEN t.transaction_type NOT IN ('issue','disposal','transfer','adjustment') THEN t.destination_store_id
        ELSE NULL
    END,
    quantity_delta=CASE
        WHEN t.transaction_type IN ('issue','disposal','transfer') THEN -l.quantity
        WHEN t.transaction_type IN ('opening_balance','purchase_receipt','return') THEN l.quantity
        WHEN t.transaction_type='adjustment' AND t.source_store_id IS NOT NULL THEN -l.quantity
        WHEN t.transaction_type='adjustment' THEN l.quantity
        ELSE 0
    END
FROM stock_transactions t
WHERE t.id=l.transaction_id;

INSERT INTO stock_transaction_lines(
    transaction_id,product_id,batch_id,asset_id,quantity,unit_cost,remarks,
    quantity_delta,source_store_id,destination_store_id
)
SELECT l.transaction_id,l.product_id,l.batch_id,l.asset_id,l.quantity,l.unit_cost,l.remarks,
       l.quantity,NULL,t.destination_store_id
FROM stock_transaction_lines l
JOIN stock_transactions t ON t.id=l.transaction_id
WHERE t.transaction_type='transfer';

CREATE INDEX stock_transaction_lines_source_store_idx ON stock_transaction_lines(source_store_id);
CREATE INDEX stock_transaction_lines_destination_store_idx ON stock_transaction_lines(destination_store_id);
