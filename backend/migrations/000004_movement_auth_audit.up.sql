CREATE TABLE consumable_issues (
    transaction_id UUID PRIMARY KEY REFERENCES stock_transactions(id) ON DELETE RESTRICT,
    ticket_number TEXT,
    recipient_employee_id UUID REFERENCES employees(id) ON DELETE RESTRICT,
    issued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID REFERENCES users(id) ON DELETE RESTRICT
);

CREATE TABLE device_movements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_id UUID NOT NULL REFERENCES stock_transactions(id) ON DELETE RESTRICT,
    asset_id UUID NOT NULL REFERENCES serialized_assets(id) ON DELETE RESTRICT,
    movement_type_id UUID REFERENCES movement_types(id) ON DELETE RESTRICT,
    source_employee_id UUID REFERENCES employees(id) ON DELETE RESTRICT,
    destination_employee_id UUID REFERENCES employees(id) ON DELETE RESTRICT,
    source_location TEXT,
    destination_location TEXT,
    ticket_number TEXT
);
CREATE INDEX device_movements_transaction_idx ON device_movements(transaction_id);
CREATE INDEX device_movements_asset_idx ON device_movements(asset_id);

CREATE TABLE audit_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    action TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id UUID,
    details JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX audit_events_entity_idx ON audit_events(entity_type,entity_id);
CREATE INDEX audit_events_date_idx ON audit_events(created_at DESC);

INSERT INTO permissions(code,name)
VALUES('master.read','Read master data')
ON CONFLICT(code) DO NOTHING;

INSERT INTO role_permissions(role_id,permission_id)
SELECT r.id,p.id
FROM roles r CROSS JOIN permissions p
WHERE r.code='administrator'
   OR (r.code='store_manager' AND p.code IN ('master.read','master.manage'))
   OR (r.code='store_officer' AND p.code IN ('master.read','master.manage'))
   OR (r.code='procurement_officer' AND p.code IN ('master.read','master.manage'))
   OR (r.code='auditor' AND p.code='master.read')
ON CONFLICT DO NOTHING;
