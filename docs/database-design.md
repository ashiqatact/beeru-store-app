# Proposed PostgreSQL Database Design

## 1. Design Goals

- Preserve the legacy business entities and original IDs for reconciliation.
- Use PostgreSQL constraints and transactions for data integrity.
- Keep serialized devices separate from non-serialized consumables.
- Record every stock-changing event in an append-only ledger.
- Support approvals, reversals, partial receipt, movement history, and verification.
- Use UTF-8 for Arabic and English text.
- Keep master data reusable across inventory, procurement, and reporting.

## 2. Naming and Key Strategy

- Lowercase snake_case for tables, columns, constraints, and indexes.
- Use `UUID` primary keys for new business records.
- Store legacy SQL Server integer keys in `legacy_id` columns only during migration.
- Use `BIGSERIAL`/`bigint` sequence IDs where UUID exposure is not needed, but remain consistent within modules.
- All business tables use a primary key.
- Use soft deletion (`deleted_at`) only for master data. Posted stock and procurement transactions use status/reversal records, not deletes.
- Use `TIMESTAMPTZ` for timestamps and `DATE` for business dates.
- Use `NUMERIC(18,4)` for prices and totals unless accounting policy requires another precision.
- Store job numbers, identity numbers, and telephone numbers as `TEXT` or `VARCHAR`.
- All tables should include `created_at`, `updated_at`, `created_by`, and `updated_by` where the actor is known; transaction tables add relevant approved/voided fields.

## 3. Organization and Master Data

### Buildings and stores

- `buildings`
- `stores`
- `departments`
- `sections`

`stores.building_id` references `buildings.id`. Building and store names have English and Arabic fields.

### Employees

- `employees`

Employee fields include English/Arabic names, identification number, job number, department, section, job title, building, floor, room, telephone, mobile, email, status, category, and verification state. Department and section are separate master tables only if the legacy values prove reusable.

### Staff and security

- `users`
- `roles`
- `permissions`
- `role_permissions`
- `user_roles`
- `login_history`
- `audit_logs`

Users optionally link to employees and store `password_hash`, never a plaintext password. Role and permission checks are enforced in the backend and again through workflow service rules where necessary.

### Lookup tables

- `categories`
- `vendors`
- `manufacturers`
- `device_types`
- `device_models`
- `consumable_products`
- `conditions`
- `device_statuses`
- `movement_types`
- `transaction_purposes`

## 4. Product and Item Master

### `device_models`

Contains manufacturer, type, category, model name, lifecycle, description, software metadata, and suggested price.

### `serialized_assets`

Contains an individual device identity:

- device name/code
- model
- serial number
- asset tag
- MAC address
- condition
- status
- warranty expiry
- purchase information
- current store/location
- current employee/custodian
- verification state
- remarks

Unique constraints are conditional on migration findings. Serial number and asset tag should become unique only after legacy duplicates are resolved.

### `consumable_products`

Contains item name, model, manufacturer, unit of measure, category, description, reorder level, obsolete flag, and optional manufacturer product code.

### `consumable_batches`

Contains batch number, invoice number, vendor, purchase order item, received date, warranty/expiry, rack/location, and purchase attributes.

### `consumable_balances`

One row per store and consumable product/batch:

- `store_id`
- `consumable_batch_id`
- `quantity`
- `reserved_quantity`

The legacy data is migrated into opening-balance batches and ledger transactions.

## 5. Procurement

- `purchase_requests`
- `purchase_request_items`
- `purchase_request_status_history`
- `purchase_orders`
- `purchase_order_items`
- `goods_receipts`
- `goods_receipt_lines`

A purchase request has one or more request items and a submitted/approved/rejected/cancelled lifecycle. A purchase order may reference a request and has one or more PO items.

`goods_receipt_lines.received_quantity` is constrained to be non-negative. Receipt application checks the sum of received quantities against `purchase_order_items.ordered_quantity`. An override requires an explicit approved authorization and reason.

`purchase_receipt_lines` also link to consumable batch creation or serialized asset acquisition where appropriate. A receipt creates inventory events in the same database transaction.

## 6. Inventory Ledger

### `stock_transactions`

One header per stock operation:

- transaction number
- transaction type
- transaction date
- source store
- destination store
- employee/recipient
- requested by
- processed by
- purpose
- reference document
- remarks
- status
- reversal transaction reference
- created/updated audit fields

### `stock_transaction_lines`

Each stock-changing line identifies:

- consumable product or serialized asset
- consumable batch
- quantity
- source/destination store
- source/destination balances
- unit cost
- line remarks

### Transaction types

- opening balance
- purchase receipt
- consumable issue
- stock transfer
- stock return
- stock adjustment
- device issue
- device movement
- device return
- disposal
- reversal/correction

The ledger is append-only. Corrections add negative and/or positive reversal rows and remain linked to the original transaction.

## 7. Device State and Movement

- `device_movements`
- `device_movement_devices`

Every movement records source store/location, destination store/location, employee before/after, movement type, purpose, ticket, processor, date, remarks, and status.

`serialized_assets.current_store_id`, `current_employee_id`, `current_location`, and `status_id` are a maintained current-state projection. They must be updated only in the same transaction that inserts the movement ledger. Individual state history is reconstructable from movement records.

## 8. Consumable Issues

- `consumable_issues`
- `consumable_issue_lines`

The issue header includes ticket, store, employee, purpose, processor, date, and remarks. Each line identifies a consumable batch/product and quantity.

Issue posting rechecks stock in a transaction and creates an issue-specific ledger entry. It rejects negative stock unless an explicitly authorized stock-adjustment or override process exists.

## 9. Disposals and Verification

### `device_disposals`

Supports whole-device or component disposal, approval, disposal date, reason, notes, last custodian, and attachment.

Component disposition can be modeled separately as `component_disposals` because it does not imply that the whole device is retired.

### Inventory verification

- `inventory_verification_sessions`
- `inventory_verification_lines`

A session locks the expected store/scoping data for review. Lines identify expected/physically counted quantities or devices and discrepancy status.

Verification does not mutate balances. Posting discrepancies creates approved stock adjustments or asset status corrections in a separate transaction. Excess, missing, and damaged results remain auditable.

## 10. Attachments

- `attachments`

Attachments store file metadata, storage key/path, MIME type, uploader, upload time, and polymorphic reference fields. The polymorphic reference is represented by explicit foreign-key columns for documents/movement/transactions when practical, avoiding a single ambiguous text link.

## 11. Core Constraints

Suggested rules:

- Quantity columns use `NUMERIC(18,4)` or `INTEGER` only for unit-counted consumables. Zero and negative are rejected according to operation rules.
- Stock balances cannot be negative by default.
- Receipt lines cannot exceed outstanding PO quantity unless an authorization override is recorded.
- Issued quantities cannot exceed available stock.
- Device movement rejects disposed, missing, or already-in-use state combinations when the business state machine is configured.
- Stock transaction headers and line counts are posted atomically.
- Master records require unique business codes/names where the legacy data is clean.
- Important foreign keys use `RESTRICT`; only operational soft deletion is permitted for master data.
- Transaction tables use no cascade deletes.

## 12. Stock Posting Pattern

For a stock-changing operation:

1. Begin a database transaction.
2. Lock the relevant store/batch or device rows.
3. Validate the source/destination and current quantity/status.
4. Insert the transaction header.
5. Insert transaction lines.
6. Update consumable balances or asset current state.
7. Insert audit data.
8. Commit atomically.

Any validation or database failure rolls back every change.

## 13. Proposed Mermaid ER Diagram

```mermaid
erDiagram
  buildings ||--o{ stores : contains
  stores ||--o{ consumable_balances : holds
  stores ||--o{ serialized_assets : locates
  employees ||--o{ serialized_assets : currently_custodian

  users o|--|| employees : optional_employee
  users ||--o{ user_roles : has
  roles ||--o{ user_roles : assigned
  roles ||--o{ role_permissions : grants
  permissions ||--o{ role_permissions : included

  manufacturers ||--o{ device_models : manufactures
  device_types ||--o{ device_models : classifies
  categories ||--o{ consumable_products : classifies

  device_models ||--o{ serialized_assets : defines
  conditions ||--o{ serialized_assets : has
  device_statuses ||--o{ serialized_assets : has

  vendors ||--o{ consumable_batches : supplies
  consumable_products ||--o{ consumable_batches : produced_as
  consumable_batches ||--o{ consumable_balances : stocked_as

  purchase_requests ||--o{ purchase_request_items : contains
  purchase_requests o|--o{ purchase_orders : authorizes
  purchase_orders ||--o{ purchase_order_items : contains
  purchase_request_items o|--o{ purchase_order_items : sourced_by
  purchase_orders ||--o{ goods_receipts : receives
  goods_receipts ||--o{ goods_receipt_lines : contains
  purchase_order_items ||--o{ goods_receipt_lines : delivered_by

  goods_receipts ||--o{ stock_transactions : posts
  stock_transactions ||--o{ stock_transaction_lines : contains
  stock_transaction_types ||--o{ stock_transactions : types

  consumable_issues ||--o{ consumable_issue_lines : contains
  consumable_issue_lines }o--|| consumable_batches : issues
  stock_transactions o|--|| consumable_issues : represents

  movement_types ||--o{ device_movements : types
  transaction_purposes ||--o{ device_movements : reasons
  device_movements ||--o{ device_movement_devices : contains
  serialized_assets ||--o{ device_movement_devices : moved

  inventory_verification_sessions ||--o{ inventory_verification_lines : contains
  stores ||--o{ inventory_verification_sessions : verifies

  serialized_assets o|--o{ device_disposals : disposed
  serialized_assets o|--o{ component_disposals : components_disposed
  attachments }o--o| stock_transactions : references
  attachments }o--o| device_movements : references
  attachments }o--o| purchase_orders : references

  buildings {
    uuid id PK
    text name_en
    text name_ar
  }
  stores {
    uuid id PK
    uuid building_id FK
    text name_en
  }
  employees {
    uuid id PK
    text name_ar
    text name_en
    text job_number
  }
  users {
    uuid id PK
    uuid employee_id FK
    text password_hash
  }
  device_models {
    uuid id PK
    uuid manufacturer_id FK
  }
  serialized_assets {
    uuid id PK
    uuid model_id FK
    uuid store_id FK
    uuid employee_id FK
    text serial_number
    text asset_tag
  }
  consumable_products {
    uuid id PK
    text name
  }
  consumable_batches {
    uuid id PK
    uuid product_id FK
    uuid vendor_id FK
  }
  consumable_balances {
    uuid store_id PK
    uuid batch_id PK
    numeric quantity
  }
  purchase_requests {
    uuid id PK
    text request_number
  }
  purchase_orders {
    uuid id PK
    uuid request_id FK
    uuid vendor_id FK
  }
  goods_receipts {
    uuid id PK
    uuid purchase_order_id FK
  }
  stock_transactions {
    uuid id PK
    text transaction_number
    uuid transaction_type_id FK
  }
  stock_transaction_lines {
    uuid id PK
    uuid transaction_id FK
  }
```
