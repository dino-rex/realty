# Realty SQL Schema Summary

## Export Status

The Realty MDF/LDF pair was successfully attached to SQL Server Express and exported.

- Server: `DESKTOP-55H9T56\SQLEXPRESS`
- SQL Server: SQL Server 2022 Express, version `16.0.1000.6`
- Database: `Realty`
- Connected as: `DESKTOP-55H9T56\GoogApp`
- Export folder: `schema-export`

SQL Server upgraded the database file format from version `661` to version `957` during attach. Keep the original files in `database-intake` as the source copy.

## Export Files

| File | Contents |
| --- | --- |
| `00-server.csv` | SQL Server/database/version details |
| `01-tables-columns.csv` | Full table and column inventory with types, nullability, identity, and defaults |
| `02-primary-keys.csv` | Primary key columns |
| `03-foreign-keys.csv` | Declared foreign keys; empty in this database |
| `04-indexes.csv` | Index inventory |
| `05-programmable-objects.csv` | Stored procedure/view/function parameters |
| `06-row-counts.csv` | Row counts per table |
| `07-object-definitions.sql` | Stored procedure/view/function definitions |
| `procedure-list.txt` | Application procedure name list, excluding old `dt_*` design-time procedures |

## Tables

The database contains 24 tables:

| Table | Columns | Rows |
| --- | ---: | ---: |
| `AddressBuffer` | 6 | 0 |
| `Contract` | 25 | 402 |
| `ContractStatus` | 2 | 3 |
| `Directive` | 5 | 23 |
| `dtproperties` | 7 | 0 |
| `File` | 7 | 0 |
| `HMenuItems` | 5 | 5 |
| `Location` | 20 | 12 |
| `LocationStatus` | 2 | 4 |
| `Manifest` | 6 | 154 |
| `ManifestCategory` | 4 | 3 |
| `ManifestVersion` | 5 | 17 |
| `Note` | 7 | 7,843 |
| `Parameter` | 3 | 1 |
| `PaymentInterval` | 4 | 3 |
| `PaymentMethod` | 2 | 3 |
| `RentPayment` | 15 | 3,534 |
| `RentReceiptBuffer` | 5 | 0 |
| `Role` | 4 | 2 |
| `Tenant` | 23 | 117 |
| `Transaction` | 18 | 3,670 |
| `TransactionType` | 7 | 8 |
| `User` | 14 | 2 |
| `VMenuItems` | 6 | 6 |

## Constraints And Indexes

- Primary keys exist for the main tables, including `Contract`, `Location`, `Tenant`, `RentPayment`, `Transaction`, `User`, manifests, lookups, and menu/directive tables.
- No declared foreign keys were found. Relationships are enforced by stored procedures and application logic rather than database FK constraints.
- Indexes exist on the high-traffic link columns, including `File.LocationId`, `File.TenantId`, `Note.LocationId`, `Note.TenantId`, `Note.ContractId`, `Transaction.LocationId`, `Transaction.TenantId`, `Transaction.ContractId`, and transaction date/type columns.

## Stored Procedures

The export contains 74 non-`dt_*` application stored procedures. Major procedure groups:

- Authentication/users: `Login`, `UpdatePassword`, `UpdateLastLogin`, `SetUserInactive`, `GetUserData`, `GetUsers`, `InsertUpdateUser`, `ResetPassword`, `DeleteUser`
- Locations: `GetLocationData`, `GetLocations`, `InsertUpdateLocation`, `CheckLocationHaveContractId`, `GetLocationByRoomAddress`, `GetLocationStatusList`
- Tenants: `GetTenantData`, `GetTenants`, `GetTenantList`, `InsertUpdateTenant`, `CheckTenantIdentity`
- Contracts/rent: `GetContractData`, `InsertContract`, `InsertRentPayment`, `GetRentPaymentByContract`, `GetRentPaymentMaintenanceByContract`, `PostRentPaymentToTransaction`, `PostDepositToTransaction`
- Receipts/transactions: `InsertRentReceiptBuffer`, `DeleteRentReceiptBuffer`, `GetRentPaymentReceipt`, `InsertTransaction`, `ProcessPostRentPaymentToTransaction`
- Files/history: `InsertFile`, `GetFileByLocation`, `GetFileByTenant`, `GetHistoryByLocation`, `GetHistoryByTenant`
- Menus/security: `GetHMenuItems`, `GetVMenuItems`, `GetPageDirective`, `GetControlDirective`
- Manifest/admin: `GetManifestList`, `InsertManifest`, `InsertManifestCategory`, `InsertManifestVersion`, `ManifestVersionRelease`
- Lookups: role, payment interval, payment method, status, parameter, and transaction lookup procedures

## Migration Notes

- The React app should continue to use a backend API rather than connecting directly to SQL Server.
- Phase one should wrap these stored procedures and return JSON.
- Because there are no foreign keys, the API should preserve the existing stored procedure rules before attempting relational cleanup.
- The `User` table stores SHA1-era password hashes and short salts; support compatibility during migration, but upgrade password hashing after successful login.
