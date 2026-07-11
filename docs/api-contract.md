# Realty API Contract

The original ASP.NET app calls SQL Server stored procedures directly from Web Forms code-behind. The React app should not connect directly to SQL Express from the browser. Add a backend API that wraps the existing procedures and returns JSON.

## Required Environment

```env
SQLSERVER_HOST=localhost
SQLSERVER_DATABASE=Realty
SQLSERVER_USER=RealtyUser
SQLSERVER_PASSWORD=replace-with-secret
JWT_SECRET=replace-with-secret
UPLOAD_ROOT=./Files
```

Do not commit Phil's production password. The old password was embedded in `web.config`; move it to environment secrets during migration.

## Suggested Routes

| React area | HTTP route | Legacy procedure/source |
| --- | --- | --- |
| Login | `POST /api/auth/login` | `Login`, `UpdateLastLogin` |
| Password | `POST /api/auth/password` | `UpdatePassword`, `ResetPassword` |
| Navigation/directives | `GET /api/me/navigation` | `GetHMenuItems`, `GetPageDirective`, `GetControlDirective` |
| Locations | `GET /api/locations` | `GetLocationData`, `GetLocationByRoomAddress` |
| Location save | `POST /api/locations` | `InsertUpdateLocation` |
| Location contract check | `GET /api/locations/:id/active-contract` | `GetContractIdActiveByLocation`, `CheckLocationHaveContractId` |
| Tenants | `GET /api/tenants` | `GetTenantData`, `CheckTenantIdentity` |
| Tenant save | `POST /api/tenants` | `InsertUpdateTenant` |
| Contracts | `GET /api/contracts` | `GetContractData`, `GetNextContractId` |
| Contract save | `POST /api/contracts` | `InsertContract`, `SetContractVoidComplete` |
| Payments | `GET /api/contracts/:id/payments` | `GetRentPaymentByContract`, `GetRentPaymentMaintenanceByContract` |
| Rent collection | `POST /api/rent-collection/post` | `InsertRentPayment`, `InsertRentReceiptBuffer`, `PostRentPaymentToTransaction`, `PostDepositToTransaction` |
| Receipts | `GET /api/receipts/:id` | `GetRentPaymentReceipt`, `DeleteRentReceiptBuffer` |
| Users | `GET /api/users`, `POST /api/users` | `GetUserData`, `InsertUpdateUser`, `SetUserInactive` |
| Manifests | `GET /api/manifests`, `POST /api/manifests/release` | `GetManifestList`, `InsertManifest`, `InsertManifestCategory`, `InsertManifestVersion`, `ManifestVersionRelease` |
| Files | `POST /api/files` | `InsertFile` plus filesystem upload |
| Files | `GET /api/locations/:id/files`, `GET /api/tenants/:id/files` | `GetFileByLocation`, `GetFileByTenant` |
| History | `GET /api/locations/:id/history`, `GET /api/tenants/:id/history` | `GetHistoryByLocation`, `GetHistoryByTenant` |
| Transactions | `GET /api/locations/:id/transactions`, `GET /api/tenants/:id/transactions` | `GetTransactionByLocation`, `GetTransactionByTenant` |
| Lookups | `GET /api/lookups/:name` | `GetRoleName`, `GetPaymentIntervalName`, `GetPaymentMethodName`, `GetLocationStatusName`, `GetContractStatusName`, `GetParameterValue` |

## Backend Recommendation

Use ASP.NET Core Web API or Node.js only as a server-side wrapper around SQL Server. Keep the stored procedures during phase one so Phil can compare the React screens with the old application before deeper database refactoring.

## Data Still Needed From Phil

- Exported schema and stored procedure definitions from the attached database
- Any seeded lookup data for roles, payment methods, statuses, and manifest categories
- Confirmation of which uploaded files in `Files/` are production data versus test data

## Database Attach/Export

The database attach and export scripts live in `../database`. After attaching the MDF/LDF, compare SQL Server's actual stored procedure definitions with `../database/procedure-usage.md`.
