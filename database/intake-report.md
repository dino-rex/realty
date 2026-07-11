# Realty Database Intake Report

## Files Received

The database files were copied into the local workspace for investigation:

| File | Size | Last modified | SHA-256 |
| --- | ---: | --- | --- |
| `database-intake/Realty.mdf` | 6,881,280 bytes | 23/06/2026 11:41:02 PM | `E22C90A3822E013DC1CBEF3D74A745D68EB9B00BB18D20D76F082B661F356708` |
| `database-intake/Realty.ldf` | 1,048,576 bytes | 23/06/2026 11:41:02 PM | `2308905C9B78C1A27F7CB4589DFBBBE4D8838F3061755C1B188A970810CCC379` |

The files are intentionally ignored by Git and should not be pushed to GitHub.

## Tooling Status

This session can see and copy the files, and `sqlcmd.exe` is available at:

`C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\SQLCMD.EXE`

However, no SQL Server, LocalDB, Docker, or `sqlservr.exe` database engine is available. Because MDF/LDF files are SQL Server engine files, a full schema/data export still requires attaching them to SQL Server Express or Developer Edition.

## Raw MDF Findings

A read-only binary text scan of `Realty.mdf` confirmed that the supplied files are the missing Realty database. The MDF contains SQL Server catalog material for:

- Database logical name: `Realty_Data`
- Database role/user material including `RealtyRole`
- Tables or primary keys for `Location`, `Tenant`, `Contract`, `RentPayment`, `Transaction`, `TransactionType`, `Operator`, `Role`, `Note`, `Files`, `Parameter`, `Status`, `ContractStatus`, `Directive`, `Manifest`, `ManifestCategory`, `ManifestVersion`, and menu items
- Defaults/indexes for lease dates, payment methods, bond amounts, tenant banking fields, receipt numbers, notes, files, and audit columns
- Stored procedure names that match and extend the ASP.NET Web Forms code inventory

## Additional Procedures Seen In MDF

These names appear in the database file in addition to the procedures already found in the ASP.NET code:

- `DeleteUser`
- `GetAddressList`
- `GetContractByLocation`
- `GetContractDataByLocation`
- `GetFileByLocation`
- `GetFileByTenant`
- `GetHistoryByLocation`
- `GetHistoryByTenant`
- `GetLocationStatusList`
- `GetManifestCategoryList`
- `GetManifestVersionLatest`
- `GetManifestVersionList`
- `GetPaymentIntervalList`
- `GetPaymentIntervalUnit`
- `GetPaymentMethodList`
- `GetRentPaymentListByRentCollectionDate`
- `GetRoleList`
- `GetTenantList`
- `GetTransactionByLocation`
- `GetTransactionByTenant`
- `GetUsers`
- `GetVMenuItems`
- `InsertTransaction`

## Migration Implication

The React migration should keep the SQL Server stored procedures as the phase-one source of truth. The next implementation step is to add a backend API that attaches/connects to this database and exposes JSON endpoints to the React app.
