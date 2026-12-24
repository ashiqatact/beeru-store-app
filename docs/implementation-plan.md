# Phase 1 Implementation Plan

## 1. Deliverables Completed by This Phase

- Legacy schema inventory
- Legacy relationship and integrity analysis
- Legacy-to-postgreSQL mapping
- Proposed normalized PostgreSQL architecture
- Mermaid ER diagrams
- Migration and validation strategy
- Open business-rule questions

## 2. Proposed Database Migrations

Implementation should begin only after design approval.

1. Foundation and shared types
   - UUID helpers or identity strategy
   - audit columns
   - soft-delete convention
   - application settings
2. Organization and security
   - buildings, stores, departments, sections
   - employees
   - users, roles, permissions
   - login history and audit logs
3. Lookup and product master data
   - categories, conditions, statuses
   - manufacturers, device types, device models
   - consumable products and batches
4. Asset and stock state
   - serialized assets
   - consumable balances
   - stock transaction types
   - stock transactions and lines
5. Procurement
   - purchase requests and items
   - purchase orders and items
   - goods receipts and lines
6. Transactions
   - consumable issues
   - device movements
   - disposals
   - adjustments, transfers, and returns
7. Verification and attachments
   - verification sessions and lines
   - attachment metadata

## 3. Migration Sequence

1. Snapshot/export the SQL Server database without modifying it.
2. Create a staging schema.
3. Import raw legacy tables preserving original values.
4. Profile duplicates and orphan references.
5. Import lookup and organization masters.
6. Import vendors and manufacturers.
7. Import device and consumable product masters.
8. Import employees and reconcile staff users.
9. Import devices and batches.
10. Create opening stock balances and initial asset-state movements.
11. Import procurement and historical transactions.
12. Reconcile opening and closing balances.
13. Produce migration exception reports.
14. Review and approve unresolved items.
15. Cut over only after repeatable reconciliation passes.

## 4. Required Foundation Decisions

Before implementation, decide:

- UUID versus SQL identity
- Whether stock ledger quantity uses integer or numeric
- Which serial/asset/MAC/job fields are unique
- The authoritative employee department/location model
- Purchase and receiving workflow status names
- Asset status-transition rules
- Password reset and legacy user import policy
- Verification posting and authorization policy
- Archive behavior for deleted master records

## 5. Phase 2 Preview

After database design approval:

- Initialize the Go backend and Svelte frontend.
- Add Docker Compose, PostgreSQL, migrations, environment configuration, and structured logging.
- Implement configuration and database connection infrastructure.
- Implement shared HTTP response/error handling and validation.
- Add authentication and RBAC foundation.
- Do not implement other business modules until the approved migration is established.

## 6. Verification Gate

Before proceeding beyond Phase 1:

- Confirm the Mermaid ER diagram represents the intended modules.
- Resolve the purchase master/receipt ambiguity.
- Confirm the consumable stock model.
- Confirm employee-versus-user actor semantics.
- Confirm status-transition and override rules.
- Approve unique constraints and migration exceptions.
