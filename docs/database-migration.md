# Database Migration Plan

## What Changed With The MDF/LDF

Phil's `Realty.mdf` and `Realty.ldf` should contain the missing SQL Express database. Once attached, they will let us verify:

- Table names and relationships
- Column types, nullability, identity columns, and indexes
- Stored procedure definitions and exact parameters
- Lookup/seed data for statuses, roles, payment methods, and intervals
- Existing production or demo records

## Current Blocker

The MDF/LDF files are now visible and were copied into `database-intake` at the workspace root. SQL Server Express is installed and the database has been attached/exported.

The timeout/connection issue was caused by the Codex sandbox account failing Windows SSPI authentication. Running SQL commands as the normal Windows user `DESKTOP-55H9T56\GoogApp` fixed the connection. SQL Server also needed read access to `database-intake`, which was granted to `NT SERVICE\MSSQL$SQLEXPRESS`.

`sqlcmd` alone is not enough to attach an MDF/LDF. It is the command-line client; a SQL Server database engine service such as SQL Server Express or Developer Edition must also be installed and running.

## Migration Target

The safest migration shape is:

- GitHub Pages: hosts the React app
- Backend API: hosts authentication, SQL access, uploads, reports, and stored procedure calls
- SQL Server: attaches or restores Phil's Realty database

GitHub Pages cannot host SQL Server or run the API.

## Phase 1: Attach And Inventory

Use `database/export-full-schema.ps1` to attach/export the MDF/LDF through SQL Server Express.

The completed export is in `database/schema-export`, with a readable summary in `database/schema-summary.md`.

Use `database/export-schema.sql` to export:

- Tables and columns
- Foreign keys
- Stored procedure/view/function parameters
- Stored procedure/view/function definitions
- Row counts

Compare the exported procedure list with `database/procedure-usage.md`. The read-only intake summary is in `database/intake-report.md`.

## Phase 2: Backend Wrapper

Keep the existing stored procedures initially and expose them through API endpoints. This lowers migration risk because the React app can call modern JSON routes while the database behavior remains close to Phil's current application.

Recommended backend stack:

- ASP.NET Core Web API
- SQL Server provider
- JWT or cookie authentication
- Environment-based connection strings
- File upload endpoint for the existing `Files/L/...` and `Files/T/...` structure

## Phase 3: React Integration

Replace sample data in `src/data/sampleData.js` with API calls:

- `GET /api/locations`
- `GET /api/tenants`
- `GET /api/contracts`
- `GET /api/rent-collection`
- `GET /api/users`
- `POST /api/auth/login`

The detailed route map is in `docs/api-contract.md`.

## Security Notes

- Rotate the SQL password that was embedded in the old `web.config`.
- Do not commit MDF, LDF, BAK, connection strings, password hashes, or production tenant records to GitHub.
- The old login uses SHA1 password hashing with a very small salt. During migration, keep compatibility for existing users but upgrade hashes on successful login.
