# BRU Store Management System

BRU Store is a PostgreSQL-backed store and inventory management application with a Go API and Svelte frontend.

## Design documentation

- [Legacy schema analysis](docs/legacy-schema-analysis.md)
- [PostgreSQL database design](docs/database-design.md)
- [Mermaid ER diagram](docs/er-diagram.md)
- [Implementation plan](docs/implementation-plan.md)

## Available workflows

- First-run administrator setup, sign-in, persistent sessions, permission-based access, and audit history.
- Organization and lookup management, with representative seed data for a fresh database.
- Serialized devices, consumable opening balances, issues, returns, transfers, adjustments, and disposals.
- Purchase requests, approval, purchase orders, partial receipts, and stock reconciliation.
- Physical inventory counts with approval, discrepancy posting, and missing-device status.
- Dashboard metrics and charts, current-stock and transaction reports, CSV export, browser print/PDF, and light/dark themes.

The schema is versioned with migrations in `backend/migrations`. Sample lookup records are inserted by the initial seed migration; they are not reinserted on each application start.

## Development

The application uses a Go REST backend, Svelte/TypeScript frontend, PostgreSQL, and Docker Compose.

```bash
cp .env.example .env
docker compose up --build -d
```

Backend: `http://localhost:8080`
Frontend: `http://localhost:5173`

On a new database, use **First time? Set up administrator** on the sign-in page. Existing databases retain their user accounts and passwords across rebuilds.

Run checks with:

```bash
(cd backend && go test ./... && go build ./cmd/server)
(cd frontend && npm run check && npm run build)
```

## Not yet included

- Automated migration/import from a live legacy SQL Server database. The analysis and mapping documents are preparatory; no source connection or import utility is configured.
- Native `.xlsx` and server-generated PDF exports. CSV and browser print-to-PDF are available.
- Production deployment hardening such as TLS termination, secret management, backups, and operational monitoring. The checked-in Compose configuration and `.env.example` are for local development; replace defaults before exposing the app to a network.
