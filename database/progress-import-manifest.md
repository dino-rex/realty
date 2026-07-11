# Progress Import Manifest

## Generated Files

- DDL draft: `progress-openedge-ddl.sql`
- SQL Server data export folder: `data-export`
- Data manifest: `data-export/manifest.csv`

`data-export` is ignored by Git because it contains tenant, user, payment, and transaction data.

## Table Import Order

Use this order for first-pass import into Progress OpenEdge:

1. `Role`
2. `LocationStatus`
3. `ContractStatus`
4. `PaymentMethod`
5. `PaymentInterval`
6. `TransactionType`
7. `Parameter`
8. `HMenuItems`
9. `VMenuItems`
10. `Directive`
11. `ManifestCategory`
12. `ManifestVersion`
13. `Manifest`
14. `Location`
15. `Tenant`
16. `User`
17. `Contract`
18. `RentPayment`
19. `Transaction`
20. `Note`
21. `File`
22. `RentReceiptBuffer`
23. `AddressBuffer`

## Exported Row Counts

| Table | Rows | CSV |
| --- | ---: | --- |
| `AddressBuffer` | 0 | `dbo.AddressBuffer.csv` |
| `Contract` | 402 | `dbo.Contract.csv` |
| `ContractStatus` | 3 | `dbo.ContractStatus.csv` |
| `Directive` | 23 | `dbo.Directive.csv` |
| `File` | 0 | `dbo.File.csv` |
| `HMenuItems` | 5 | `dbo.HMenuItems.csv` |
| `Location` | 12 | `dbo.Location.csv` |
| `LocationStatus` | 4 | `dbo.LocationStatus.csv` |
| `Manifest` | 154 | `dbo.Manifest.csv` |
| `ManifestCategory` | 3 | `dbo.ManifestCategory.csv` |
| `ManifestVersion` | 17 | `dbo.ManifestVersion.csv` |
| `Note` | 7,843 | `dbo.Note.csv` |
| `Parameter` | 1 | `dbo.Parameter.csv` |
| `PaymentInterval` | 3 | `dbo.PaymentInterval.csv` |
| `PaymentMethod` | 3 | `dbo.PaymentMethod.csv` |
| `RentPayment` | 3,534 | `dbo.RentPayment.csv` |
| `RentReceiptBuffer` | 0 | `dbo.RentReceiptBuffer.csv` |
| `Role` | 2 | `dbo.Role.csv` |
| `Tenant` | 117 | `dbo.Tenant.csv` |
| `Transaction` | 3,670 | `dbo.Transaction.csv` |
| `TransactionType` | 8 | `dbo.TransactionType.csv` |
| `User` | 2 | `dbo.User.csv` |
| `VMenuItems` | 6 | `dbo.VMenuItems.csv` |

## Validation Checks

After import, validate:

- Row counts match this manifest.
- Primary key values are preserved.
- Lookup IDs still match referencing columns.
- Contract, rent payment, transaction, tenant, and location joins return expected records.
- Login compatibility works for the two migrated users before password-hash upgrade.
