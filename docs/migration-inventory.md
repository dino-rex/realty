# Legacy Migration Inventory

## Source

- Archive: `D:\Realty.zip`
- Extracted source: `../legacy-aspnet/Realty`
- Framework: ASP.NET Web Forms, .NET 3.5/4-era configuration, IIS 7 compatible
- Database: SQL Server Express database named `Realty`
- Authentication: Forms Authentication using custom login logic
- Culture: `en-AU`

## Main Screens

- `Login.aspx`
- `Admin.aspx`
- `LocationMaintenance.aspx`, `LocationReport.aspx`, `LocationDetails.aspx`
- `TenantMaintenance.aspx`, `TenantReport.aspx`, `TenantDetails.aspx`
- `ContractMaintenance.aspx`, `ContractDetails.aspx`, `ContractPaymentMaintenance.aspx`
- `RentCollectionDate.aspx`, `RentCollectionList.aspx`, `RentReceiptReport.aspx`
- `UserMaintenance.aspx`, `UserReport.aspx`
- `ManifestMaintenance.aspx`, `ManifestVersionMaintenance.aspx`, `ManifestVersionRelease.aspx`
- `UploadFile.aspx`

## Stored Procedures Found In Code

- `CheckLocationHaveContractId`
- `CheckTenantIdentity`
- `DeleteAddressBuffer`
- `DeleteRentReceiptBuffer`
- `GetAddressBufferData`
- `GetContractData`
- `GetContractIdActiveByLocation`
- `GetContractStatusName`
- `GetControlDirective`
- `GetHMenuItems`
- `GetLastContractPrevNumOfDays`
- `GetLocationByRoomAddress`
- `GetLocationData`
- `GetLocationStatusName`
- `GetManifestList`
- `GetNextContractId`
- `GetPageDirective`
- `GetParameterValue`
- `GetPaymentIntervalName`
- `GetPaymentIntervalQuantity`
- `GetPaymentMethodName`
- `GetRentPaymentByContract`
- `GetRentPaymentMaintenanceByContract`
- `GetRentPaymentReceipt`
- `GetRoleName`
- `GetTenantData`
- `GetUserData`
- `InsertAddressBuffer`
- `InsertContract`
- `InsertFile`
- `InsertManifest`
- `InsertManifestCategory`
- `InsertManifestVersion`
- `InsertNote`
- `InsertRentPayment`
- `InsertRentReceiptBuffer`
- `InsertUpdateLocation`
- `InsertUpdateTenant`
- `InsertUpdateUser`
- `Login`
- `ManifestVersionRelease`
- `PostDepositToTransaction`
- `PostRentPaymentToTransaction`
- `ResetPassword`
- `SetContractVoidComplete`
- `SetUserInactive`
- `UpdateLastLogin`
- `UpdatePassword`

## Migration Notes

- The React app is browser-only and cannot safely connect to SQL Express directly.
- A backend API is required for authentication, stored procedure calls, uploads, and reports.
- The original connection string contains a real-looking SQL username and password. Treat it as compromised and rotate it before production use.
- GitHub Pages can host the React app, but not the SQL backend. Use Azure App Service, IIS with ASP.NET Core, Render, Fly.io, or another server host for the API.
