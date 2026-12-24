# BRU Store Management System

This repository is being developed in phases as a PostgreSQL-backed store and inventory management application.

## Phase 1

- [Legacy schema analysis](docs/legacy-schema-analysis.md)
- [PostgreSQL database design](docs/database-design.md)
- [Mermaid ER diagram](docs/er-diagram.md)
- [Implementation plan](docs/implementation-plan.md)

## Development

The application uses a Go REST backend, Svelte/TypeScript frontend, PostgreSQL, and Docker Compose.

```bash
cp .env.example .env
docker compose up --build
```

Backend: `http://localhost:8080`
Frontend: `http://localhost:5173`
