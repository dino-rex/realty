# Realty SQL Server Migration

Phil's database was supplied as:

- `Realty.mdf`
- `Realty.ldf`

Those files are SQL Server data and log files. They need to be attached to a SQL Server or SQL Server Express instance before the schema, stored procedures, and seed data can be exported.

## Current Session Status

The `D:` drive is now visible. The MDF/LDF files were copied into `../../database-intake` for local investigation and are ignored by Git.

SQL Server Express is installed and the database was attached/exported successfully. See `schema-summary.md` and `schema-export`.

## Recommended Flow

1. Copy `Realty.mdf` and `Realty.ldf` into a local secure folder, for example `C:\SqlData\Realty`.
2. Attach the files to SQL Server Express using `attach-realty.sql`.
3. Run `export-schema.sql` to inventory tables, columns, keys, indexes, stored procedures, and views.
4. Generate SQL scripts from SQL Server Management Studio for full stored procedure definitions.
5. Build the backend API routes listed in `../docs/api-contract.md`.
6. Keep the React app hosted on GitHub Pages and host the SQL API separately.

You can rerun the clean export with:

```powershell
cd C:\Users\GoogApp\Documents\Realty\react-migration\database
.\export-full-schema.ps1 -Server "localhost\SQLEXPRESS"
```

The helper writes a full export into `schema-export`.

## Why This Is Separate From React

React runs in the browser. Browsers cannot safely attach or query SQL Server MDF files. The database migration needs a backend service, such as ASP.NET Core Web API, that connects to SQL Server and exposes JSON endpoints to the React app.
