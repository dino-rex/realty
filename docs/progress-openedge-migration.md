# Progress OpenEdge Migration Plan

## Target Shape

The requested target is:

- React app: browser UI hosted independently
- Progress OpenEdge SQL database: stores the migrated Realty data
- Web API: implements the old stored procedure behavior as normal service endpoints

This is cleaner than trying to port SQL Server stored procedures directly into Progress. The SQL Server procedures contain the business rules; the new API should own those rules and use Progress for persistence.

## Why Stored Procedures Become API Services

The old ASP.NET Web Forms app calls SQL Server procedures directly. For the new stack, use API endpoints as the stable contract:

- `POST /api/auth/login`
- `GET /api/locations`
- `POST /api/locations`
- `GET /api/tenants`
- `POST /api/tenants`
- `GET /api/contracts`
- `POST /api/contracts`
- `POST /api/rent-collection/post`
- `GET /api/receipts/:id`
- `GET /api/users`
- `POST /api/users`

The API can be implemented using a standard framework such as ASP.NET Core Web API. Internally, each endpoint should call Progress through the Progress OpenEdge driver/provider and reproduce the existing SQL Server procedure behavior.

## Data Migration

The SQL Server database has been exported and summarized in `../database/schema-summary.md`.

Use:

- `../database/export-sqlserver-data.ps1` to export table data from SQL Server into CSV files
- `../database/generate-progress-ddl.ps1` to generate a first-pass Progress OpenEdge SQL DDL draft
- `../database/schema-export/07-object-definitions.sql` as the source for business-rule migration
- `../database/progress-import-manifest.md` as the local import checklist

The CSV data export should remain local-only because it contains tenant/payment/user data.

Generated local artifacts:

- `../database/progress-openedge-ddl.sql`
- `../database/data-export/manifest.csv`
- `../database/data-export/dbo.<TableName>.csv`

## Schema Notes

- The Realty database has 24 tables and no declared foreign keys.
- Main business tables are `Location`, `Tenant`, `Contract`, `RentPayment`, `Transaction`, `Note`, `User`, and lookup/menu tables.
- Because there are no SQL Server foreign keys, preserve the existing load order and stored-procedure rules in the API before adding relational cleanup.
- `User` and `Transaction` are risky names in many SQL dialects; the generated DDL quotes table names, but the API should hide those details.

## Suggested Import Order

1. Lookup/security tables: `Role`, `LocationStatus`, `ContractStatus`, `PaymentMethod`, `PaymentInterval`, `TransactionType`, `Parameter`
2. Menu/directive/admin tables: `HMenuItems`, `VMenuItems`, `Directive`, `ManifestCategory`, `ManifestVersion`, `Manifest`
3. Core master data: `Location`, `Tenant`, `User`
4. Contracts and financial rows: `Contract`, `RentPayment`, `Transaction`
5. Supporting rows: `Note`, `File`, `RentReceiptBuffer`, `AddressBuffer`

## API Migration Pattern

For each old stored procedure:

1. Keep the HTTP route name business-oriented, not procedure-oriented.
2. Move SQL Server procedural logic into an API service method.
3. Use transactions in the API for operations that used multiple procedure calls, especially contract creation and rent posting.
4. Return DTOs that match the React app, not raw database rows.
5. Add compatibility password verification for old SHA1 hashes, then upgrade hashes on successful login.

Example:

| Legacy procedure | New API service |
| --- | --- |
| `Login` + `UpdateLastLogin` | `AuthService.LoginAsync` behind `POST /api/auth/login` |
| `InsertUpdateLocation` | `LocationService.SaveAsync` behind `POST /api/locations` |
| `InsertContract` + `InsertRentPayment` + `PostDepositToTransaction` | `ContractService.CreateAsync` behind `POST /api/contracts` |
| `PostRentPaymentToTransaction` | `RentCollectionService.PostAsync` behind `POST /api/rent-collection/post` |

## Recommended Framework Standard

Use ASP.NET Core Web API as the migration standard unless another platform is mandated:

- Controllers expose HTTP routes used by the React app.
- Services contain the migrated business rules from SQL Server stored procedures.
- Repositories isolate Progress OpenEdge SQL access.
- DTOs keep React independent from Progress table names and reserved words.
- Integration tests compare API results against the exported SQL Server data.

## Open Items

- Confirm the exact Progress product/version and driver available on the target host.
- Confirm whether the target API will be ASP.NET Core, Node.js, or another framework.
- Decide whether to preserve legacy table names exactly or rename to safer API-owned names.
- Confirm whether production tenant/user data is allowed to be exported as CSV on the migration machine.
