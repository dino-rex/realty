# Stored Procedure Usage From Legacy ASP.NET Code

This inventory was derived from the ASP.NET Web Forms code. It should be compared with the live database after `Realty.mdf` is attached.

## Authentication And Users

| Procedure | Purpose inferred from code | Key parameters seen |
| --- | --- | --- |
| `Login` | Fetch user, role, password hash, salt, status | `@LoginId` |
| `UpdatePassword` | Save SHA1 password hash and salt | `@LoginId`, `@Pwd`, `@Salt` |
| `UpdateLastLogin` | Stamp successful login | `@LoginId` |
| `SetUserInactive` | Lock user after failed attempts or admin action | `@LoginId`, `@UserId`, `@LastUpdatedBy` |
| `GetUserData` | User details and user reports | `@UserId`, search filters |
| `InsertUpdateUser` | Create/update user records | `@UserId`, `@OpRoleId`, `@FirstName`, `@LastName`, `@LoginId`, `@RoleId`, `@Status`, `@PhoneNumber`, `@CreatedBy`, `@LastUpdatedBy` |
| `ResetPassword` | Admin password reset | `@UserId`, `@OpRoleId`, `@LastUpdatedBy` |

## Locations

| Procedure | Purpose inferred from code | Key parameters seen |
| --- | --- | --- |
| `GetLocationData` | Load one or many locations | `@LocationId` and report filters |
| `InsertUpdateLocation` | Create/update location | `@LocationId`, `@OpRoleId`, `@RoomNum`, `@Address`, `@Suburb`, `@State`, `@StatusId`, `@PostCode`, `@Country`, `@CreatedBy`, `@LastUpdatedBy` |
| `CheckLocationHaveContractId` | Prevent unsafe location changes | `@LocationId` |
| `GetLocationByRoomAddress` | Duplicate/location lookup | `@RoomNum`, `@Address`, `@Suburb`, `@PostCode` |
| `GetContractIdActiveByLocation` | Find active contract for a location | `@LocationId` |
| `InsertAddressBuffer` / `DeleteAddressBuffer` / `GetAddressBufferData` | Temporary address selection workflow | request/session driven |

## Tenants

| Procedure | Purpose inferred from code | Key parameters seen |
| --- | --- | --- |
| `GetTenantData` | Load one or many tenants | `@TenantId` and report filters |
| `InsertUpdateTenant` | Create/update tenant | `@TenantId`, `@OpRoleId`, `@FirstName`, `@LastName`, `@DateOfBirth`, `@DriverLicence`, `@Status`, `@MobilePhone`, `@WorkPhone`, `@BSB`, `@AccountNumber`, `@PaymentMethodId`, `@CreatedBy`, `@LastUpdatedBy` |
| `CheckTenantIdentity` | Duplicate tenant check | `@FirstName`, `@LastName`, `@DateOfBirth` |

## Contracts And Rent

| Procedure | Purpose inferred from code | Key parameters seen |
| --- | --- | --- |
| `GetContractData` | Load contract details | `@ContractId` |
| `InsertContract` | Create contract and return `ContractId` | `@LocationId`, `@TenantId`, `@ContractDate`, `@RentAmount`, `@NumberOfPayments`, `@PaymentIntervalId`, `@PaymentMethodId`, `@LeaseStartDate`, `@LeaseEndDate`, `@LeasePeriod`, `@DepositBondPeriod`, `@DepositBondAmount`, `@DepositBondDate`, `@FirstPaymentDate`, `@FirstPaymentAmount`, `@FinalPaymentDate`, `@FinalPaymentAmount`, `@GraceDays`, `@CreatedBy` |
| `InsertRentPayment` | Create rent/deposit schedule rows | `@ContractId`, `@LocationId`, `@TenantId`, `@Description`, `@Amount`, `@PaymentOrder`, `@DueDate`, `@UserId` |
| `PostDepositToTransaction` | Post deposit transaction | `@TransactionDate`, `@RentPaymentId`, `@ContractId`, `@LocationId`, `@TenantId`, `@PaymentOrder`, `@Amount`, `@Comments`, `@UserId` |
| `PostRentPaymentToTransaction` | Post rent collection batch | `@TransactionDate`, `@UserId` |
| `InsertRentReceiptBuffer` | Stage receipts for print/posting | `@RentPaymentId`, `@UserId`, `@InsertNote` |
| `DeleteRentReceiptBuffer` | Clear staged receipts | none seen |
| `GetRentPaymentByContract` | Contract payment list | `@ContractId` |
| `GetRentPaymentMaintenanceByContract` | Editable payment list | `@ContractId` |
| `GetRentPaymentReceipt` | Receipt report | report/filter parameters |
| `SetContractVoidComplete` | Void or complete contract | `@ContractId`, `@VoidComplete`, `@LastUpdatedBy` |

## Menus, Lookups, And Admin

| Procedure | Purpose inferred from code |
| --- | --- |
| `GetHMenuItems`, `GetPageDirective`, `GetControlDirective` | Role-based navigation and control visibility |
| `GetRoleName`, `GetPaymentIntervalName`, `GetPaymentIntervalQuantity`, `GetPaymentMethodName`, `GetLocationStatusName`, `GetContractStatusName`, `GetParameterValue` | Lookup values |
| `GetManifestList`, `InsertManifest`, `InsertManifestCategory`, `InsertManifestVersion`, `ManifestVersionRelease` | Manifest/release administration |
| `InsertFile` | Uploaded file metadata |
| `InsertNote` | Notes attached to location, tenant, or contract |

## Additional Procedures Confirmed By MDF Scan

The supplied MDF contains additional procedure names not directly called by the extracted ASP.NET code, or not present in the first code-only inventory:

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
