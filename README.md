# Realty React Migration

This folder is a React migration scaffold for Phil's ASP.NET Web Forms Realty application.

The original ASP.NET 4.0 / IIS 7 source is preserved in `../legacy-aspnet/Realty`. The React app mirrors the main business areas and uses sample data until Phil's SQL Express database is exported or connected through an API.

## What Was Migrated

- Login and authenticated shell
- Header/navigation structure from the Web Forms controls
- Location, tenant, contract, rent collection, user, and admin work areas
- Original branding and sample uploaded property images
- A documented API/stored procedure mapping for the SQL Express backend
- GitHub Pages deployment workflow

## Local Development

Install Node.js 20 or newer, then run:

```bash
npm install
npm run dev
```

Build for hosting:

```bash
npm run build
```

## GitHub Pages Hosting

1. Create a GitHub repository.
2. Push the `react-migration` folder contents to the repository root.
3. In GitHub, open Settings > Pages and choose GitHub Actions as the source.
4. Push to `main`; `.github/workflows/pages.yml` will build and publish the React app.

## SQL Express Next Step

Phil has now provided `Realty.mdf` and `Realty.ldf`. They were copied into `../database-intake` for local investigation and are ignored by Git.

The database has been attached to SQL Server Express and exported into `database/schema-export`. The next step for a live React migration is building the backend API around the exported stored procedures.

For the Progress OpenEdge target, see `docs/progress-openedge-migration.md`. The React app already supports switching from sample data to a web API via `VITE_API_BASE_URL`.

For a clean Linux Mint installation guide, start with `docs/linux-mint-install-runbook.md`.

See:

- `database/README.md`
- `database/intake-report.md`
- `database/schema-summary.md`
- `database/schema-export`
- `database/attach-realty.sql`
- `database/export-schema.sql`
- `database/procedure-usage.md`
- `docs/database-migration.md`
- `docs/api-contract.md`
- `docs/progress-openedge-migration.md`
- `docs/linux-mint-install-runbook.md`
- `database/progress-openedge-ddl.sql`
- `database/progress-import-manifest.md`
