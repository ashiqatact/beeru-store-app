CREATE TABLE user_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash BYTEA NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX user_sessions_expiry_idx ON user_sessions(expires_at);
CREATE SEQUENCE document_number_seq;

CREATE TABLE device_models (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    manufacturer_id UUID REFERENCES manufacturers(id) ON DELETE RESTRICT,
    device_type_id UUID REFERENCES device_types(id) ON DELETE RESTRICT,
    model_name TEXT NOT NULL,
    description TEXT,
    price NUMERIC(18,4) CHECK (price IS NULL OR price >= 0),
    end_of_life DATE,
    warranty_period_months INTEGER CHECK (warranty_period_months IS NULL OR warranty_period_months >= 0),
    legacy_id BIGINT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE INDEX device_models_manufacturer_idx ON device_models(manufacturer_id);
CREATE INDEX device_models_type_idx ON device_models(device_type_id);

CREATE TABLE consumable_products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    manufacturer_id UUID REFERENCES manufacturers(id) ON DELETE RESTRICT,
    device_type_id UUID REFERENCES device_types(id) ON DELETE RESTRICT,
    description TEXT,
    unit_of_measure TEXT NOT NULL DEFAULT 'each',
    reorder_level NUMERIC(18,4) NOT NULL DEFAULT 0 CHECK (reorder_level >= 0),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE serialized_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_name TEXT NOT NULL,
    device_code TEXT,
    model_id UUID REFERENCES device_models(id) ON DELETE RESTRICT,
    serial_number TEXT,
    asset_tag TEXT,
    mac_address TEXT,
    store_id UUID REFERENCES stores(id) ON DELETE RESTRICT,
    employee_id UUID REFERENCES employees(id) ON DELETE RESTRICT,
    status_id UUID REFERENCES device_statuses(id) ON DELETE RESTRICT,
    condition_id UUID REFERENCES conditions(id) ON DELETE RESTRICT,
    warranty_expiry DATE,
    purchase_date DATE,
    purchase_price NUMERIC(18,4) CHECK (purchase_price IS NULL OR purchase_price >= 0),
    location TEXT,
    verified BOOLEAN NOT NULL DEFAULT FALSE,
    remarks TEXT,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE INDEX serialized_assets_store_idx ON serialized_assets(store_id);
CREATE INDEX serialized_assets_employee_idx ON serialized_assets(employee_id);
CREATE INDEX serialized_assets_status_idx ON serialized_assets(status_id);
CREATE INDEX serialized_assets_model_idx ON serialized_assets(model_id);
CREATE UNIQUE INDEX serialized_assets_asset_tag_uidx ON serialized_assets(asset_tag) WHERE asset_tag IS NOT NULL AND deleted_at IS NULL;
CREATE UNIQUE INDEX serialized_assets_serial_uidx ON serialized_assets(serial_number) WHERE serial_number IS NOT NULL AND deleted_at IS NULL;

CREATE TABLE consumable_batches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID NOT NULL REFERENCES consumable_products(id) ON DELETE RESTRICT,
    batch_number TEXT,
    invoice_number TEXT,
    vendor_id UUID REFERENCES vendors(id) ON DELETE RESTRICT,
    received_at DATE,
    expiry_date DATE,
    unit_cost NUMERIC(18,4) CHECK (unit_cost IS NULL OR unit_cost >= 0),
    rack TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX consumable_batches_product_idx ON consumable_batches(product_id);

CREATE TABLE consumable_balances (
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    batch_id UUID NOT NULL REFERENCES consumable_batches(id) ON DELETE RESTRICT,
    quantity NUMERIC(18,4) NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY(store_id, batch_id)
);

CREATE TABLE purchase_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    request_number TEXT NOT NULL UNIQUE,
    request_date DATE NOT NULL DEFAULT CURRENT_DATE,
    requested_by UUID REFERENCES employees(id) ON DELETE RESTRICT,
    purpose TEXT,
    department_id UUID REFERENCES departments(id) ON DELETE RESTRICT,
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','submitted','approved','rejected','cancelled','ordered')),
    notes TEXT,
    approved_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    approved_at TIMESTAMPTZ,
    created_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX purchase_requests_status_idx ON purchase_requests(status);

CREATE TABLE purchase_request_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    request_id UUID NOT NULL REFERENCES purchase_requests(id) ON DELETE RESTRICT,
    device_model_id UUID REFERENCES device_models(id) ON DELETE RESTRICT,
    consumable_product_id UUID REFERENCES consumable_products(id) ON DELETE RESTRICT,
    description TEXT,
    requested_quantity NUMERIC(18,4) NOT NULL CHECK (requested_quantity > 0),
    estimated_unit_price NUMERIC(18,4) CHECK (estimated_unit_price IS NULL OR estimated_unit_price >= 0),
    CHECK ((device_model_id IS NOT NULL)::int + (consumable_product_id IS NOT NULL)::int = 1)
);
CREATE INDEX purchase_request_items_request_idx ON purchase_request_items(request_id);

CREATE TABLE purchase_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    po_number TEXT NOT NULL UNIQUE,
    request_id UUID REFERENCES purchase_requests(id) ON DELETE RESTRICT,
    vendor_id UUID NOT NULL REFERENCES vendors(id) ON DELETE RESTRICT,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    expected_delivery_date DATE,
    status TEXT NOT NULL DEFAULT 'issued' CHECK (status IN ('draft','issued','partially_received','received','cancelled')),
    currency_code CHAR(3) NOT NULL DEFAULT 'USD',
    notes TEXT,
    created_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX purchase_orders_vendor_idx ON purchase_orders(vendor_id);
CREATE INDEX purchase_orders_status_idx ON purchase_orders(status);

CREATE TABLE purchase_order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    purchase_order_id UUID NOT NULL REFERENCES purchase_orders(id) ON DELETE RESTRICT,
    request_item_id UUID REFERENCES purchase_request_items(id) ON DELETE RESTRICT,
    device_model_id UUID REFERENCES device_models(id) ON DELETE RESTRICT,
    consumable_product_id UUID REFERENCES consumable_products(id) ON DELETE RESTRICT,
    ordered_quantity NUMERIC(18,4) NOT NULL CHECK (ordered_quantity > 0),
    unit_price NUMERIC(18,4) NOT NULL CHECK (unit_price >= 0),
    description TEXT,
    CHECK ((device_model_id IS NOT NULL)::int + (consumable_product_id IS NOT NULL)::int = 1)
);
CREATE INDEX purchase_order_items_order_idx ON purchase_order_items(purchase_order_id);

CREATE TABLE goods_receipts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    receipt_number TEXT NOT NULL UNIQUE,
    purchase_order_id UUID NOT NULL REFERENCES purchase_orders(id) ON DELETE RESTRICT,
    received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    delivery_note TEXT,
    notes TEXT,
    received_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE stock_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_number TEXT NOT NULL UNIQUE,
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('opening_balance','purchase_receipt','issue','transfer','return','adjustment','device_movement','disposal','verification_adjustment','reversal')),
    transaction_date TIMESTAMPTZ NOT NULL DEFAULT now(),
    source_store_id UUID REFERENCES stores(id) ON DELETE RESTRICT,
    destination_store_id UUID REFERENCES stores(id) ON DELETE RESTRICT,
    employee_id UUID REFERENCES employees(id) ON DELETE RESTRICT,
    purpose_id UUID REFERENCES transaction_purposes(id) ON DELETE RESTRICT,
    reference_document TEXT,
    remarks TEXT,
    status TEXT NOT NULL DEFAULT 'posted' CHECK (status IN ('posted','voided')),
    reversal_of UUID REFERENCES stock_transactions(id) ON DELETE RESTRICT,
    processed_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX stock_transactions_date_idx ON stock_transactions(transaction_date DESC);
CREATE INDEX stock_transactions_type_idx ON stock_transactions(transaction_type);
CREATE INDEX stock_transactions_employee_idx ON stock_transactions(employee_id);

CREATE TABLE stock_transaction_lines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_id UUID NOT NULL REFERENCES stock_transactions(id) ON DELETE RESTRICT,
    product_id UUID REFERENCES consumable_products(id) ON DELETE RESTRICT,
    batch_id UUID REFERENCES consumable_batches(id) ON DELETE RESTRICT,
    asset_id UUID REFERENCES serialized_assets(id) ON DELETE RESTRICT,
    quantity NUMERIC(18,4) NOT NULL CHECK (quantity > 0),
    unit_cost NUMERIC(18,4) CHECK (unit_cost IS NULL OR unit_cost >= 0),
    remarks TEXT,
    CHECK ((product_id IS NOT NULL)::int + (asset_id IS NOT NULL)::int = 1),
    CHECK (asset_id IS NULL OR quantity = 1)
);
CREATE INDEX stock_transaction_lines_transaction_idx ON stock_transaction_lines(transaction_id);
CREATE INDEX stock_transaction_lines_product_idx ON stock_transaction_lines(product_id);
CREATE INDEX stock_transaction_lines_asset_idx ON stock_transaction_lines(asset_id);

CREATE TABLE goods_receipt_lines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    goods_receipt_id UUID NOT NULL REFERENCES goods_receipts(id) ON DELETE RESTRICT,
    purchase_order_item_id UUID NOT NULL REFERENCES purchase_order_items(id) ON DELETE RESTRICT,
    quantity NUMERIC(18,4) NOT NULL CHECK (quantity > 0),
    product_batch_id UUID REFERENCES consumable_batches(id) ON DELETE RESTRICT,
    asset_id UUID REFERENCES serialized_assets(id) ON DELETE RESTRICT
);
CREATE INDEX goods_receipt_lines_receipt_idx ON goods_receipt_lines(goods_receipt_id);

CREATE TABLE inventory_verification_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_number TEXT NOT NULL UNIQUE,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    status TEXT NOT NULL DEFAULT 'in_progress' CHECK (status IN ('in_progress','review','approved','posted','cancelled')),
    started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at TIMESTAMPTZ,
    created_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    approved_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    approved_at TIMESTAMPTZ,
    notes TEXT
);

CREATE TABLE inventory_verification_lines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID NOT NULL REFERENCES inventory_verification_sessions(id) ON DELETE RESTRICT,
    product_id UUID REFERENCES consumable_products(id) ON DELETE RESTRICT,
    batch_id UUID REFERENCES consumable_batches(id) ON DELETE RESTRICT,
    asset_id UUID REFERENCES serialized_assets(id) ON DELETE RESTRICT,
    expected_quantity NUMERIC(18,4) NOT NULL DEFAULT 0,
    counted_quantity NUMERIC(18,4),
    condition_id UUID REFERENCES conditions(id) ON DELETE RESTRICT,
    notes TEXT,
    CHECK ((product_id IS NOT NULL)::int + (asset_id IS NOT NULL)::int = 1)
);

CREATE TABLE device_disposals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    asset_id UUID NOT NULL REFERENCES serialized_assets(id) ON DELETE RESTRICT,
    disposal_date DATE NOT NULL DEFAULT CURRENT_DATE,
    reason TEXT NOT NULL,
    approved_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    approved_at TIMESTAMPTZ,
    transaction_id UUID REFERENCES stock_transactions(id) ON DELETE RESTRICT,
    created_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE attachments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    file_name TEXT NOT NULL,
    storage_key TEXT NOT NULL,
    mime_type TEXT NOT NULL,
    size_bytes BIGINT NOT NULL CHECK(size_bytes >= 0),
    uploaded_by UUID REFERENCES users(id) ON DELETE RESTRICT,
    transaction_id UUID REFERENCES stock_transactions(id) ON DELETE RESTRICT,
    purchase_order_id UUID REFERENCES purchase_orders(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO departments(name_en, name_ar, code) VALUES
('Information Technology','تقنية المعلومات','IT'),
('Finance','المالية','FIN'),
('Administration','الإدارة','ADM')
ON CONFLICT DO NOTHING;

INSERT INTO buildings(name_en, name_ar, location) VALUES
('Main Building','المبنى الرئيسي','Head Office'),
('Operations Building','مبنى العمليات','Operations')
ON CONFLICT DO NOTHING;

INSERT INTO stores(building_id, code, name_en, name_ar)
SELECT b.id, seed.code, seed.name_en, seed.name_ar
FROM (VALUES ('MAIN-STORE','Main Store','المخزن الرئيسي'),('IT-STORE','IT Store','مخزن تقنية المعلومات')) AS seed(code,name_en,name_ar)
CROSS JOIN LATERAL (SELECT id FROM buildings WHERE name_en='Main Building' ORDER BY created_at LIMIT 1) b
ON CONFLICT DO NOTHING;

INSERT INTO sections(department_id, code, name_en, name_ar)
SELECT d.id, seed.code, seed.name_en, seed.name_ar
FROM (VALUES ('IT-INFRA','Infrastructure','البنية التحتية'),('IT-SUPPORT','IT Support','الدعم الفني'),('FIN-AP','Accounts Payable','الحسابات')) AS seed(code,name_en,name_ar)
JOIN departments d ON d.code=split_part(seed.code,'-',1)
ON CONFLICT DO NOTHING;

INSERT INTO categories(name_en, name_ar, code) VALUES
('Computing','الحوسبة','COMPUTING'),
('Printing','الطباعة','PRINTING'),
('Networking','الشبكات','NETWORKING'),
('Office Supplies','المستلزمات المكتبية','OFFICE')
ON CONFLICT DO NOTHING;

INSERT INTO vendors(name_en, name_ar, contact_person, telephone, email) VALUES
('Sample Technology Supplies','مورد التقنية التجريبي','Procurement Desk','+000 555 0100','sales@example.invalid'),
('Sample Office Products','مورد المستلزمات التجريبي','Sales Desk','+000 555 0101','orders@example.invalid')
ON CONFLICT DO NOTHING;

INSERT INTO manufacturers(name, name_ar) VALUES
('Generic Computing','أجهزة حاسوب عامة'),
('Generic Printing','طابعات عامة'),
('Generic Networking','شبكات عامة')
ON CONFLICT DO NOTHING;

INSERT INTO device_types(name_en, name_ar, is_consumable, legacy_id) VALUES
('Desktop Computer','حاسوب مكتبي',FALSE,NULL),
('Laptop','حاسوب محمول',FALSE,NULL),
('Printer','طابعة',FALSE,NULL),
('Network Device','جهاز شبكات',FALSE,NULL),
('Printer Consumable','مستهلكات الطابعة',TRUE,NULL),
('Office Consumable','مستهلكات مكتبية',TRUE,NULL)
ON CONFLICT DO NOTHING;

INSERT INTO conditions(name_en, name_ar, code) VALUES
('New','جديد','NEW'),
('Good','جيد','GOOD'),
('Fair','مقبول','FAIR'),
('Damaged','تالف','DAMAGED')
ON CONFLICT DO NOTHING;

INSERT INTO device_statuses(name_en, name_ar, code) VALUES
('In Store','في المخزن','IN_STORE'),
('Assigned','مخصص','ASSIGNED'),
('Under Repair','قيد الإصلاح','REPAIR'),
('Disposed','مستبعد','DISPOSED'),
('Missing','مفقود','MISSING')
ON CONFLICT DO NOTHING;

INSERT INTO movement_types(name_en, name_ar, code) VALUES
('Issue to Employee','صرف لموظف','ISSUE'),
('Return to Store','إرجاع للمخزن','RETURN'),
('Store Transfer','تحويل بين المخازن','TRANSFER'),
('Employee Transfer','نقل عهدة','EMPLOYEE_TRANSFER'),
('Location Change','تغيير موقع','LOCATION_CHANGE')
ON CONFLICT DO NOTHING;

INSERT INTO transaction_purposes(name_en, name_ar, code, description) VALUES
('Operational Use','استخدام تشغيلي','OPERATIONAL','Business operations'),
('New Employee Setup','تجهيز موظف جديد','NEW_EMPLOYEE','Equipment for a new employee'),
('Replacement','استبدال','REPLACEMENT','Replacement of existing equipment'),
('Repair','إصلاح','REPAIR','Repair and maintenance')
ON CONFLICT DO NOTHING;

INSERT INTO permissions(code,name)
VALUES('master.read','Read master data')
ON CONFLICT(code) DO NOTHING;

INSERT INTO role_permissions(role_id, permission_id)
SELECT r.id, p.id
FROM roles r CROSS JOIN permissions p
WHERE (r.code='administrator')
   OR (r.code='store_manager' AND p.code IN ('inventory.read','inventory.manage','procurement.read','master.read','master.manage','audit.read'))
   OR (r.code='store_officer' AND p.code IN ('inventory.read','inventory.manage','master.read','master.manage'))
   OR (r.code='procurement_officer' AND p.code IN ('inventory.read','procurement.read','procurement.manage','master.read','master.manage'))
   OR (r.code='auditor' AND p.code IN ('inventory.read','procurement.read','master.read','audit.read'))
ON CONFLICT DO NOTHING;
