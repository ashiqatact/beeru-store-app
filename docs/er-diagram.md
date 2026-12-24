# ER Diagram

The diagram below represents the proposed PostgreSQL architecture. It consolidates the legacy product split and legacy import tables are intentionally absent.

```mermaid
erDiagram
  buildings ||--o{ stores : contains
  stores ||--o{ consumable_balances : holds
  stores ||--o{ serialized_assets : locates
  employees o|--o{ serialized_assets : custodian

  users o|--|| employees : employee_account
  users ||--o{ user_roles : assigned
  roles ||--o{ user_roles : includes
  roles ||--o{ role_permissions : has
  permissions ||--o{ role_permissions : included

  manufacturers ||--o{ device_models : makes
  device_types ||--o{ device_models : categorizes
  categories ||--o{ consumable_products : categorizes
  device_models ||--o{ serialized_assets : defines
  conditions ||--o{ serialized_assets : condition
  device_statuses ||--o{ serialized_assets : status

  vendors ||--o{ consumable_batches : supplies
  consumable_products ||--o{ consumable_batches : product
  consumable_products ||--o{ consumable_balances : balance
  consumable_batches ||--o{ consumable_balances : batch
  stores ||--o{ consumable_balances : store

  employees o|--o{ purchase_requests : requests
  purchase_requests ||--o{ purchase_request_items : contains
  purchase_requests o|--o{ purchase_orders : creates
  vendors ||--o{ purchase_orders : supplier
  purchase_orders ||--o{ purchase_order_items : contains
  purchase_request_items o|--o{ purchase_order_items : fulfills
  purchase_orders ||--o{ goods_receipts : receives
  goods_receipts ||--o{ goods_receipt_lines : contains
  purchase_order_items o|--o{ goods_receipt_lines : receives

  transaction_types ||--o{ stock_transactions : types
  stock_transactions ||--o{ stock_transaction_lines : contains
  stores o|--o{ stock_transactions : source
  stores o|--o{ stock_transactions : destination

  consumable_products o|--o{ stock_transaction_lines : line
  consumable_batches o|--o{ stock_transaction_lines : batch
  serialized_assets o|--o{ stock_transaction_lines : asset

  employees o|--o{ consumable_issues : receives
  stores o|--o{ consumable_issues : issues
  consumable_issues ||--o{ consumable_issue_lines : contains
  consumable_products ||--o{ consumable_issue_lines : issues
  consumable_batches o|--o{ consumable_issue_lines : batch

  movement_types ||--o{ device_movements : types
  transaction_purposes o|--o{ device_movements : purpose
  device_movements ||--o{ device_movement_devices : includes
  serialized_assets ||--o{ device_movement_devices : moved

  stores ||--o{ inventory_verification_sessions : scope
  inventory_verification_sessions ||--o{ inventory_verification_lines : contains
  serialized_assets o|--o{ inventory_verification_lines : verifies
  consumable_products o|--o{ inventory_verification_lines : verifies

  serialized_assets o|--o{ device_disposals : disposed
  serialized_assets o|--o{ component_disposals : component
  users o|--o{ audit_logs : performs

  buildings {
    uuid id PK
    text name_en
    text name_ar
    text location
    boolean active
  }
  stores {
    uuid id PK
    uuid building_id FK
    text code
    text name_en
  }
  employees {
    uuid id PK
    text name_en
    text name_ar
    text identification_number
    text job_number
  }
  users {
    uuid id PK
    uuid employee_id FK
    text password_hash
    boolean active
  }
  roles {
    uuid id PK
    text code
  }
  permissions {
    uuid id PK
    text code
  }
  manufacturers {
    uuid id PK
    text name
  }
  device_types {
    uuid id PK
    text name
  }
  device_models {
    uuid id PK
    uuid manufacturer_id FK
    uuid device_type_id FK
    text name
  }
  serialized_assets {
    uuid id PK
    uuid model_id FK
    uuid store_id FK
    uuid employee_id FK
    uuid status_id FK
    text serial_number
    text asset_tag
  }
  consumable_products {
    uuid id PK
    text name
    text unit_of_measure
  }
  consumable_batches {
    uuid id PK
    uuid product_id FK
    uuid vendor_id FK
    text batch_number
  }
  consumable_balances {
    uuid store_id PK
    uuid batch_id PK
    numeric quantity
  }
  purchase_requests {
    uuid id PK
    text request_number
    uuid requested_by
  }
  purchase_request_items {
    uuid id PK
    uuid request_id FK
  }
  purchase_orders {
    uuid id PK
    uuid request_id FK
    uuid vendor_id FK
    text po_number
  }
  purchase_order_items {
    uuid id PK
    uuid purchase_order_id FK
    uuid request_item_id FK
  }
  goods_receipts {
    uuid id PK
    uuid purchase_order_id FK
  }
  goods_receipt_lines {
    uuid id PK
    uuid goods_receipt_id FK
    uuid purchase_order_item_id FK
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
  consumable_issues {
    uuid id PK
    text ticket_number
  }
  consumable_issue_lines {
    uuid id PK
    uuid issue_id FK
  }
  device_movements {
    uuid id PK
    text ticket_number
  }
  device_movement_devices {
    uuid id PK
    uuid movement_id FK
    uuid asset_id FK
  }
  inventory_verification_sessions {
    uuid id PK
    uuid store_id FK
  }
  inventory_verification_lines {
    uuid id PK
    uuid session_id FK
  }
  device_disposals {
    uuid id PK
    uuid asset_id FK
  }
```
