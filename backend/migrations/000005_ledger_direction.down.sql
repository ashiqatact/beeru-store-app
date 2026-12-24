DROP INDEX IF EXISTS stock_transaction_lines_destination_store_idx;
DROP INDEX IF EXISTS stock_transaction_lines_source_store_idx;
DELETE FROM stock_transaction_lines l
USING stock_transactions t
WHERE l.transaction_id=t.id
  AND t.transaction_type='transfer'
  AND l.quantity_delta>0
  AND l.destination_store_id=t.destination_store_id;
ALTER TABLE stock_transaction_lines
    DROP COLUMN IF EXISTS destination_store_id,
    DROP COLUMN IF EXISTS source_store_id,
    DROP COLUMN IF EXISTS quantity_delta;
