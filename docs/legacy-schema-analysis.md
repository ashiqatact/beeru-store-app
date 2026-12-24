# Legacy Schema Analysis

## 1. Scope

This document analyzes `BRUStore_old_schema.sql`, a Microsoft SQL Server schema export. The export contains table definitions and two user-defined functions. It does not contain table data, foreign-key constraints, secondary indexes, views, triggers, stored procedures, or data-quality reports.

Consequently, relationships named only by columns such as `FKStoreID` or `FKEmpID` are treated as strong legacy conventions, not enforced database constraints. These relationships require migration validation and a final PostgreSQL constraint decision.

## 2. Complete Table Inventory

| Table | Primary key | Module/classification | Purpose |
|---|---|---|---|
| `Barcode` | None | Legacy/import/report | Denormalized label-printing snapshot containing manufacturer, model, serial/tag/MAC, location, and employee fields. |
| `Inventory2024(StoreDevices)` | None | Legacy/import/report | 2024 store-device inventory snapshot; a period-specific import table, not a durable inventory source. |
| `BRU_Buildings` | `BuildingID` | Core master | Buildings and locations. |
| `BRU_Category` | `CatId` | Lookup/master | Employee or item category lookup; its exact use is unclear. |
| `BRU_ComponentDisposal` | `CompDisposalID` | Transaction/legacy | Disposal record for a removed device component, with serial, status, backup status, and notes. |
| `BRU_Conditions` | `ConditionID` | Lookup/master | Device or consumable condition. |
| `BRU_ConsumableIssueDetails` | `IssueDetailsID` | Transaction | Consumable quantities issued under an issue master. |
| `BRU_ConsumableIssueMaster` | `IssueMasterID` | Transaction | Consumable issue header, employee/building/store, ticket, and processor. |
| `BRU_ConsumableModel` | `ModelID` | Core master | Consumable product/model definitions. It supports parent models and appears to share device-type concepts. |
| `BRU_Consumables` | `ItemID` | Core stock | Consumable stock-instance or batch record, with store, quantity, vendor, purchase, batch, and rack data. |
| `BRU_DeviceMovementDetails` | `MovementDetailsID` | Transaction | List of devices in a movement header. |
| `BRU_DeviceMovementMaster` | `MovementMasterID` | Transaction | Device movement header: type, ticket, store, employee, building, and purpose. |
| `BRU_Devices` | `DeviceID` | Core asset | Individual serialized device and current operational attributes. |
| `BRU_DeviceType` | `TypeID` | Lookup/master | Device type classification, including consumable/non-consumable indicator. |
| `BRU_Employees` | `EmpID` | Core master | Employee identity and work-location attributes. |
| `BRU_EmpWatchList` | `EmpWatchID` | Unclear/operational | Employee watch-list entry, maintained by a staff member, with list number and notes. |
| `BRU_FollowUp` | `FollowUpID` | Operational/unclear | Tasks or follow-ups with priority, dates, status, reminders, and notifications. |
| `BRU_Inventory` | `InventoryID` | Legacy/import/unclear | Physical inventory snapshot or list keyed by job number, model, serial, and asset tag. |
| `BRU_Manufactures` | `ManID` | Lookup/master | Manufacturer names. |
| `BRU_Models` | `ModelID` | Core master | Serialized-device model data, including manufacturer, vendor, lifecycle, price, and software fields. |
| `BRU_MovementTypes` | `MovementTypeID` | Lookup/master | Device movement types. |
| `BRU_PurchaseMaster` | `PurchaseMasterID` | Transaction | Consolidated receiving/purchase header; overlaps purchase orders and master/line receiving data. |
| `BRU_PurchaseOrderItems` | `POItemID` | Transaction | Purchase-order quantities linked to request items. |
| `BRU_PurchaseOrders` | `POID` | Transaction | Purchase-order header and supplier, date, status, and total. |
| `BRU_PurchaseRequestItems` | `RequestItemID` | Transaction | Requested items, quantities, categories, and legacy unit price. |
| `BRU_PurchaseRequests` | `RequestID` | Transaction | Purchase-request header and requester. |
| `BRU_Settings` | None | System/config/legacy | Keyless application settings with version and active flag. |
| `BRU_Staffs` | `StaffID` | Security/legacy | Legacy application users and plaintext-sensitive password field. |
| `BRU_Status` | `StatusID` | Lookup/master | Device status names. |
| `BRU_StoreFiles` | `FileID` | Supporting | Attachment metadata for movement records and batch numbers. |
| `BRU_Stores` | `StoreID` | Core master | Store names and building association. |
| `BRU_TransactionPurpose` | `PurposeID` | Lookup/master | Transaction purpose names and active status. |
| `BRU_Vendors` | `VendorID` | Core master | Vendor contact and identity details. |
| `Procurement` | None | Unclear/system | Company name and date only; likely not a procurement transaction. |
| `StoreEmp` | None | Legacy/import | Flat employee/store sample or export containing float telephone/job numbers. |
| `TEMP` | None | Legacy/temp | Temporary or ad hoc table with no obvious current business purpose. |

Two SQL Server functions are also present:

- `fnSplit`: generic comma-separated string splitter.
- `IsValid`: movement validation based on movement type and device status. It defines status/type combinations and appears to return an error-like inverse validation value.

## 3. Module Summary

### Organization and staff

- `BRU_Buildings`, `BRU_Stores`, `BRU_Employees`, `BRU_Staffs`
- `BRU_Category`, `BRU_FollowUp`, `BRU_EmpWatchList`

### Serialized devices

- `BRU_Devices`, `BRU_Models`, `BRU_Manufactures`, `BRU_DeviceType`
- `BRU_Conditions`, `BRU_Status`

### Consumables

- `BRU_Consumables`, `BRU_ConsumableModel`

### Device movements and issues

- `BRU_DeviceMovementMaster`, `BRU_DeviceMovementDetails`
- `BRU_MovementTypes`, `BRU_TransactionPurpose`
- `BRU_ComponentDisposal`

### Consumable issues

- `BRU_ConsumableIssueMaster`, `BRU_ConsumableIssueDetails`

### Procurement

- `BRU_PurchaseRequests`, `BRU_PurchaseRequestItems`
- `BRU_PurchaseOrders`, `BRU_PurchaseOrderItems`
- `BRU_PurchaseMaster`, `BRU_Vendors`

### Attachments and supporting data

- `BRU_StoreFiles`
- `Barcode`, `Inventory2024(StoreDevices)`, `BRU_Inventory`

## 4. Inferred Relationships

The following relationships are inferred from column names and business semantics. None is explicitly declared in the export.

| Source | Column | Likely target |
|---|---|---|
| `BRU_Stores` | `FKBuildingID` | `BRU_Buildings.BuildingID` |
| `BRU_Employees` | `FKCatId` | `BRU_Category.CatId` |
| `BRU_Devices` | `FKModelID` | `BRU_Models.ModelID` |
| `BRU_Devices` | `FKStoreID` | `BRU_Stores.StoreID` |
| `BRU_Devices` | `FKEmpID` | `BRU_Employees.EmpID` |
| `BRU_Devices` | `FKStatusID` | `BRU_Status.StatusID` |
| `BRU_Devices` | `FKConditionID` | `BRU_Conditions.ConditionID` |
| `BRU_Devices` | `FKPOItemID` | `BRU_PurchaseOrderItems.POItemID` |
| `BRU_Devices` | `FKUpdatedBy` | `BRU_Staffs.StaffID` |
| `BRU_Models` | `FKManID` | `BRU_Manufactures.ManID` |
| `BRU_Models` | `FKDeviceType` | `BRU_DeviceType.TypeID` |
| `BRU_Models` | `FKVendorID` | `BRU_Vendors.VendorID` |
| `BRU_ConsumableModel` | `FKManID` | `BRU_Manufactures.ManID` |
| `BRU_ConsumableModel` | `FKDeviceType` | `BRU_DeviceType.TypeID` |
| `BRU_ConsumableModel` | `FKParantModelID` | `BRU_ConsumableModel.ModelID` |
| `BRU_Consumables` | `FKModelID` | `BRU_ConsumableModel.ModelID` |
| `BRU_Consumables` | `FKStoreID` | `BRU_Stores.StoreID` |
| `BRU_Consumables` | `FKVendorID` | `BRU_Vendors.VendorID` |
| `BRU_Consumables` | `FKPOItemID` | `BRU_PurchaseOrderItems.POItemID` |
| `BRU_Consumables` | `FKConditionID` | `BRU_Conditions.ConditionID` |
| `BRU_Consumables` | `FKUpdatedBy` | `BRU_Staffs.StaffID` |
| `BRU_ConsumableIssueMaster` | `FKEmpID` | `BRU_Employees.EmpID` |
| `BRU_ConsumableIssueMaster` | `FKStoreID` | `BRU_Stores.StoreID` |
| `BRU_ConsumableIssueMaster` | `FKBuildingID` | `BRU_Buildings.BuildingID` |
| `BRU_ConsumableIssueDetails` | `FKIssueMasterID` | `BRU_ConsumableIssueMaster.IssueMasterID` |
| `BRU_ConsumableIssueDetails` | `FKModelID` | `BRU_ConsumableModel.ModelID` |
| `BRU_DeviceMovementMaster` | `FKMovementTypeID` | `BRU_MovementTypes.MovementTypeID` |
| `BRU_DeviceMovementMaster` | `FKStoreID` | `BRU_Stores.StoreID` |
| `BRU_DeviceMovementMaster` | `FKBuildingID` | `BRU_Buildings.BuildingID` |
| `BRU_DeviceMovementMaster` | `FKEmpID` | `BRU_Employees.EmpID` |
| `BRU_DeviceMovementMaster` | `PurposeID` | `BRU_TransactionPurpose.PurposeID` |
| `BRU_DeviceMovementDetails` | `FKMovementMasterID` | `BRU_DeviceMovementMaster.MovementMasterID` |
| `BRU_DeviceMovementDetails` | `FKDeviceID` | `BRU_Devices.DeviceID` |
| `BRU_ComponentDisposal` | `DeviceID` | `BRU_Devices.DeviceID` |
| `BRU_ComponentDisposal` | `LastUserID` | `BRU_Employees.EmpID` |
| `BRU_PurchaseRequests` | `RequestedBy` | `BRU_Employees.EmpID` or staff |
| `BRU_PurchaseRequestItems` | `FKRequestID` | `BRU_PurchaseRequests.RequestID` |
| `BRU_PurchaseRequestItems` | `CategoryID` | `BRU_Category.CatId` |
| `BRU_PurchaseRequestItems` | `ItemID` | Ambiguous legacy item reference |
| `BRU_PurchaseOrders` | `FKRequestID` | `BRU_PurchaseRequests.RequestID` |
| `BRU_PurchaseOrders` | `SupplierID` | `BRU_Vendors.VendorID` |
| `BRU_PurchaseOrderItems` | `FKPOID` | `BRU_PurchaseOrders.POID` |
| `BRU_PurchaseOrderItems` | `FKRequestItemID` | `BRU_PurchaseRequestItems.RequestItemID` |

## 5. Identified Problems

### Integrity

- The export contains no explicit foreign keys, so orphaned records are possible.
- `BRU_PurchaseOrderItems.POItemID` has no primary-key constraint.
- `Barcode`, `Inventory2024(StoreDevices)`, `BRU_Settings`, `Procurement`, `StoreEmp`, and `TEMP` have no primary key.
- Several business identifiers are nullable, including item names, model names, status names, categories, and request numbers.
- `BRU_PurchaseRequestItems.RequestItemID` is `bigint`, while `FKRequestItemID` and `POItemID` use `int`, producing unnecessary type mismatches.
- `BRU_PurchaseRequests.RequestID` is `bigint`, while request-item `FKRequestID` is `int`.
- `BRU_PurchaseMaster.PurchaseMasterID` is `bigint`, while purchase/receipt references are inconsistent.
- `BRU_StoreFiles.MovementMasterID` implies an attachment relationship but may point to a movement or purchase master and is not constrained.

### Data types

- Job numbers and telephone numbers are already `nvarchar` in most employee/asset tables. `StoreEmp.JobNo` and `StoreEmp.TelNo` incorrectly use `float`.
- `BRU_Models.Price` and `BRU_ConsumableModel.Price` use `nvarchar(50)` and must become `NUMERIC`.
- `BRU_PurchaseRequestItems.Price` is `decimal(18,0)`, which discards fractional currency values.
- Unbounded `nvarchar(max)` values are used for remarks and descriptions where bounded text would not add value.
- Legacy `nchar` columns pad values and should not be used in PostgreSQL for names or codes.
- `ManYear` and `Version` are `int`; their intended ranges and semantics should be validated.
- Several dates use `datetime` where `DATE` is sufficient, while `EntryDate` and movement/issue timestamps should remain `TIMESTAMPTZ`.

### Stock and transactions

- Consumable stock is stored directly in `BRU_Consumables.Qty`, with no stock ledger in the export.
- `BRU_Consumables` appears to mix stock balance, batch, invoice, vendor, purchase, and product information.
- Consumable issue details reference a model rather than an explicit stock/batch record.
- The device table combines identity, current store, status, custodian, verification, purchase, and location.
- `BRU_PurchaseMaster` is neither clearly linked to `BRU_PurchaseOrders` nor to a normalized receipt-line structure.
- There is no receipt-quantity or ordered-versus-received quantity ledger.
- No stock adjustment, stock transfer, stock return, reversal, or balance table is present as a normalized structure.
- The `IsValid` function appears to couple one status to a movement type, but it is in-memory logic and not a complete state machine.
- Device movement details do not store source/destination, current custodian snapshot, quantity, or movement attributes at detail level.

### Normalization and naming

- Manufacturer names are misspelled as `Manufactures`.
- Consistent snake_case is absent.
- `Category`, `DeviceType`, `Status`, `Conditions`, `MovementTypes`, and `TransactionPurpose` are separate independent lookups.
- `BRU_Models` and `BRU_ConsumableModel` duplicate model concepts.
- `FKEmpID`, `LastUserID`, `RequestedBy`, `FKUpdatedBy`, and `StaffID` represent overlapping people actors without an explicit user-versus-employee model.
- `PONumber`, `DeliveryNote`, and `POItemID` are mixed across receipt and item tables.
- `BatchNo` is used across devices, consumables, purchases, and files but has no consistent definition.
- `EmpStatus` is free text rather than a controlled status.
- `Verified` is duplicated and semantically vague.

### Security and audit

- `BRU_Staffs.Password` is not a password-authentication design and must not be migrated as-is.
- Legacy rights are stored as free text in `Rights`.
- No role-permission join tables, login history, or structured audit log exists.
- Several headers have `FKUpdatedBy`, but no `created_at`, `updated_at`, created-by, or approved-by lifecycle.
- Posted transactions are not protected from deletion or reversal in the export.
- Uploaded-by is a name string in `BRU_StoreFiles`; it should reference a user.

### Indexing

- Only primary-key indexes are visible.
- Foreign-key-like columns such as store, status, employee, model, vendor, purchase, and movement IDs lack visible secondary indexes.
- No unique constraints are visible for request numbers, PO numbers, serial numbers, asset tags, MAC addresses, or job numbers.

## 6. Proposed Improvements

- Replace direct stock quantities with `consumable_balances` plus append-only `stock_transactions`/ledger entries.
- Separate product masters from serialized instances and from consumable stock batches.
- Normalize employees and application users; preserve employee data without making every employee an application user.
- Replace legacy rights text with role, permission, and role-permission tables.
- Introduce explicit workflow status tables and status history rather than nullable free-text status fields.
- Add `created_at`, `updated_at`, `created_by`, `updated_by`, and where relevant `approved_by`/`approved_at`.
- Use `BIGINT` or consistent UUID keys for every business entity. The recommended design uses UUIDs for externally addressed records and `BIGINT` legacy-ID mapping fields.
- Replace document batch-number conventions with explicit document numbers and line/receipt IDs.
- Convert all monetary fields to `NUMERIC(18,4)` or a separately agreed precision.
- Implement soft deletion for master data and immutable/voided status for posted transactions.
- Use database constraints and transaction functions/services to prevent negative stock and over-receipt.

## 7. Classifications

- **Core business tables:** buildings, stores, employees, devices, models/manufacturers/device types, consumables, movement and issue headers/details, purchase request/order/receipt-related tables, vendors.
- **Lookup/master tables:** category, conditions, status, movement types, transaction purposes.
- **Transaction tables:** purchase requests, purchase orders, purchase master, issue tables, movement tables, component disposal.
- **Legacy/import tables:** Barcode, inventory 2024 snapshot, BRU_Inventory, StoreEmp, TEMP, Procurement.
- **Unclear purpose:** EmpWatchList, FollowUp, Settings.

## 8. Unclear Business Rules Requiring Clarification

1. Are `BRU_PurchaseMaster` and `BRU_PurchaseOrders` used together for one receipt workflow, or does purchase master represent older independent purchasing data?
2. Is `BRU_Consumables` one balance record or one batch/receipt record? Can duplicate models exist across stores and batches?
3. What business identifier is `BatchNo`, and is it unique?
4. How are purchase request item `ItemID` values interpreted: device model, consumable model, category, or free product?
5. Which actor should be stored on transactions: employee, application staff/user, or both?
6. Are unique asset tags, serial numbers, MAC addresses, and job numbers enforced in the original business process?
7. What are the valid device status transitions and temporary-issue semantics?
8. How should component disposal differ from whole-device disposal?
9. What is the purpose and active lifecycle of `BRU_EmpWatchList` and `BRU_FollowUp`?
10. Should old `Password` values be treated as unusable imports or as candidate users after a password-reset process?
11. Are Arabic and English names required, optional, or one authoritative field?
12. Are physical inventory discrepancies stored in `BRU_Inventory` or only maintained externally?

## 9. Legacy-to-New Migration Mapping

### Master data

| Legacy table/column | New PostgreSQL destination | Migration rule |
|---|---|---|
| `BRU_Buildings.BuildingID/BuildingName/Location/BuildingNameAr/BStatus` | `buildings.id/legacy_id/name/location/name_ar/active` | Preserve ID in `legacy_id`; validate names; map active flag. |
| `BRU_Stores.StoreID/FKBuildingID/StoreName` | `stores.id/legacy_id/building_id/name` | Validate building references. |
| `BRU_Employees.*` | `employees.*` | Split category if normalized; preserve free-text legacy department/location temporarily if no master exists. |
| `BRU_Staffs.StaffID/StaffName/JobNumber/Rights/Status` | `users.legacy_staff_id/profile fields/active` | Import no password; require reset. Map rights separately to roles only after rules are agreed. |
| `BRU_Vendors.*` | `vendors.*` | Preserve contact values; deduplicate only with review. |
| `BRU_Manufactures.*` | `manufacturers.*` | Trim padded text and deduplicate exact names. |
| `BRU_Models.*` | `device_models.*` | Move price to numeric after validation. |
| `BRU_ConsumableModel.*` | `consumable_products.*` | Resolve parent model and manufacturer/type links. |
| `BRU_Category.*` | `categories.*` | Preserve; determine whether category applies to employees or items. |
| `BRU_DeviceType.*` | `device_types.*` | Map is_consumable and device_group. |
| `BRU_Conditions.*` | `conditions.*` | Preserve names and add normalized code. |
| `BRU_Status.*` | `device_statuses.*` | Preserve names and seed transition rules explicitly. |
| `BRU_MovementTypes.*` | `movement_types.*` | Preserve names; add code. |
| `BRU_TransactionPurpose.*` | `transaction_purposes.*` | Preserve active flag and description. |

### Product and stock

| Legacy table/column | New PostgreSQL destination | Migration rule |
|---|---|---|
| `BRU_Devices.DeviceID` | `serialized_assets.id/legacy_id` | Preserve original ID; validate model/store/status/employee references. |
| `BRU_Devices.SerialNumber/AssetTag/MAC/WarrantyEndDate` | Asset identity fields | Trim text; report duplicates and invalid MAC formats. |
| `BRU_Devices.FKEmpID/FKStoreID/LastLocation/FKStatusID` | Assignment/location/status fields | Reconcile into current asset state plus initial ledger/history rows. |
| `BRU_Consumables.ItemID/ItemName/FKModelID/Qty/FKStoreID` | `consumable_products`, `consumable_batches`, `consumable_balances` | Split model, batch/receipt, and location balance; preserve quantity as opening balance. |
| `BRU_Consumables.BatchNo/InvoiceNo/FKVendorID/PONumber` | Batch/vendor/purchase fields | Normalize only after business meaning is confirmed. |
| `BRU_Consumables.FKPOItemID` | `goods_receipt_lines.purchase_order_item_id` | Map if purchase order items can be matched. |

### Transactions

| Legacy table/column | New PostgreSQL destination | Migration rule |
|---|---|---|
| `BRU_PurchaseRequests.*` | `purchase_requests` and `purchase_request_items` | Preserve request IDs/numbers; import statuses with a documented default if absent. |
| `BRU_PurchaseOrders.*` | `purchase_orders` and `purchase_order_items` | Preserve IDs and request links; validate supplier and ordered quantities. |
| `BRU_PurchaseMaster.*` | `goods_receipts` or legacy migration staging | Do not assume without clarification; map staging first and reconcile in review. |
| `BRU_ConsumableIssueMaster/Details` | `stock_transactions` and `stock_transaction_lines` | Generate consumable issue transactions, opening balance if needed. |
| `BRU_DeviceMovementMaster/Details` | `stock_transactions` and `device_movements` | Create one movement header and one device line per detail. |
| `BRU_ComponentDisposal.*` | `device_disposals` or component records | Preserve as a separate component-disposal record until data model review. |
| `BRU_StoreFiles.*` | `attachments` | Preserve file metadata; do not migrate file bytes unless storage exists. |

### Import/unclear tables

| Legacy table/column | New PostgreSQL destination | Migration rule |
|---|---|---|
| `Inventory2024(StoreDevices).*` | Staging/verification import only | Do not overwrite live balances; reconcile as historical snapshot. |
| `BRU_Inventory.*` | Staging/verification import only | Convert into verification records or report duplicate evidence. |
| `Barcode.*` | No master-table destination | Use as a label-print data source only. |
| `StoreEmp.*` | Reconciliation report and employee/user staging | Convert job/tel float values to strings; do not silently round. |
| `TEMP.*` | Quarantine or unresolved staging | Migrate only if owner and business purpose are confirmed. |
| `Procurement.*` | Quarantine | Confirm whether this is organization metadata or obsolete data. |
| `BRU_Settings.*`, `BRU_FollowUp.*`, `BRU_EmpWatchList.*` | No direct required module or staging | Document separately and migrate only when requirements are confirmed. |

## 10. Migration Safety Requirements

- Read from a snapshot or read-only copy; never modify the SQL Server source.
- Use a separate staging schema for raw values and original IDs.
- Generate validation reports for orphan IDs, duplicate business identifiers, invalid numeric values, invalid dates, missing names, and negative quantities.
- Preserve original IDs in `legacy_id` fields to support reconciliation.
- Convert float job/tel values to strings before any migration.
- Import master data before products and transactions.
- Import opening stock through an explicit opening-balance transaction.
- Reconcile closing balances after each migration batch.
- Support resumable batches and checksums; treat the migration as an audited operation.
