CREATE TABLE buildings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_en TEXT NOT NULL,
    name_ar TEXT,
    location TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX buildings_legacy_id_uidx ON buildings (legacy_id) WHERE legacy_id IS NOT NULL;

CREATE TABLE stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    building_id UUID REFERENCES buildings(id) ON DELETE RESTRICT,
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX stores_code_uidx ON stores (code) WHERE code IS NOT NULL;
CREATE UNIQUE INDEX stores_legacy_id_uidx ON stores (legacy_id) WHERE legacy_id IS NOT NULL;
CREATE INDEX stores_building_idx ON stores (building_id);

CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX departments_code_uidx ON departments (code) WHERE code IS NOT NULL;

CREATE TABLE sections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    department_id UUID REFERENCES departments(id) ON DELETE RESTRICT,
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE employees (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_en TEXT,
    name_ar TEXT,
    identification_number TEXT,
    job_number TEXT,
    department_id UUID REFERENCES departments(id) ON DELETE RESTRICT,
    section_id UUID REFERENCES sections(id) ON DELETE RESTRICT,
    job_title TEXT,
    building_id UUID REFERENCES buildings(id) ON DELETE RESTRICT,
    floor TEXT,
    room TEXT,
    telephone TEXT,
    mobile TEXT,
    email TEXT,
    status TEXT NOT NULL DEFAULT 'active',
    category_id UUID,
    verified BOOLEAN NOT NULL DEFAULT FALSE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX employees_job_number_uidx ON employees (job_number) WHERE job_number IS NOT NULL;
CREATE UNIQUE INDEX employees_identification_uidx ON employees (identification_number) WHERE identification_number IS NOT NULL;
CREATE UNIQUE INDEX employees_legacy_id_uidx ON employees (legacy_id) WHERE legacy_id IS NOT NULL;
CREATE INDEX employees_department_idx ON employees (department_id);
CREATE INDEX employees_section_idx ON employees (section_id);

CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    description TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID REFERENCES employees(id) ON DELETE RESTRICT,
    username TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE role_permissions (
    role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    permission_id UUID NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE user_roles (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

CREATE TABLE login_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    username TEXT NOT NULL,
    success BOOLEAN NOT NULL,
    ip_address TEXT,
    user_agent TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX categories_code_uidx ON categories(code) WHERE code IS NOT NULL;

ALTER TABLE employees
    ADD CONSTRAINT employees_category_fkey
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT;

CREATE TABLE vendors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_en TEXT NOT NULL,
    name_ar TEXT,
    contact_person TEXT,
    telephone TEXT,
    email TEXT,
    address TEXT,
    notes TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX vendors_legacy_id_uidx ON vendors(legacy_id) WHERE legacy_id IS NOT NULL;

CREATE TABLE manufacturers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE device_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    is_consumable BOOLEAN NOT NULL DEFAULT FALSE,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE conditions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE device_statuses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE movement_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE transaction_purposes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT,
    name_en TEXT NOT NULL,
    name_ar TEXT,
    description TEXT,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    legacy_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ
);

INSERT INTO roles(code, name, description)
VALUES
    ('administrator', 'Administrator', 'Full system administration'),
    ('store_manager', 'Store Manager', 'Manages inventory and store operations'),
    ('store_officer', 'Store Officer', 'Processes stock transactions'),
    ('procurement_officer', 'Procurement Officer', 'Manages purchasing'),
    ('auditor', 'Read-only Auditor', 'Reviews records without modification')
ON CONFLICT(code) DO NOTHING;

INSERT INTO permissions(code, name)
VALUES
    ('inventory.read', 'Read inventory'),
    ('inventory.manage', 'Manage inventory'),
    ('procurement.read', 'Read procurement'),
    ('procurement.manage', 'Manage procurement'),
    ('master.manage', 'Manage master data'),
    ('users.manage', 'Manage users'),
    ('audit.read', 'Read audit logs')
ON CONFLICT(code) DO NOTHING;

INSERT INTO role_permissions(role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.code = 'administrator'
ON CONFLICT DO NOTHING;
