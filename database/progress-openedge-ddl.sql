-- Draft Progress OpenEdge SQL DDL generated from SQL Server schema.
-- Review reserved words, identity/sequence behavior, and BIT/boolean mappings before production import.

CREATE TABLE "AddressBuffer" (
  "Address" VARCHAR(100),
  "Suburb" VARCHAR(50),
  "State" VARCHAR(20),
  "PostCode" VARCHAR(10),
  "Country" VARCHAR(50),
  "CreatedDate" TIMESTAMP NOT NULL
);

CREATE TABLE "Contract" (
  "ContractId" INTEGER NOT NULL,
  "LocationId" INTEGER NOT NULL,
  "TenantId" INTEGER NOT NULL,
  "ContractDate" TIMESTAMP NOT NULL,
  "RentAmount" DECIMAL(9,2) NOT NULL,
  "NumberOfPayments" INTEGER NOT NULL,
  "PaymentIntervalId" INTEGER NOT NULL,
  "PaymentMethodId" INTEGER NOT NULL,
  "LeaseStartDate" TIMESTAMP NOT NULL,
  "LeaseEndDate" TIMESTAMP NOT NULL,
  "LeasePeriod" DECIMAL(9,2) NOT NULL,
  "DepositBondPeriod" DECIMAL(9,2) NOT NULL,
  "DepositBondAmount" DECIMAL(9,2) NOT NULL,
  "DepositBondDate" TIMESTAMP NOT NULL,
  "StatusId" INTEGER NOT NULL,
  "Active" SMALLINT NOT NULL,
  "FirstPaymentDate" TIMESTAMP NOT NULL,
  "FirstPaymentAmount" DECIMAL(9,2) NOT NULL,
  "FinalPaymentAmount" DECIMAL(9,2) NOT NULL,
  "FinalPaymentDate" TIMESTAMP NOT NULL,
  "GraceDays" INTEGER NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  "LastUpdated" TIMESTAMP NOT NULL,
  "LastUpdatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_Contract" PRIMARY KEY ("ContractId")
);

CREATE TABLE "ContractStatus" (
  "StatusId" INTEGER NOT NULL,
  "StatusName" VARCHAR(20) NOT NULL,
  CONSTRAINT "PK_ContractStatus" PRIMARY KEY ("StatusId")
);

CREATE TABLE "Directive" (
  "DirectiveId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "RoleId" INTEGER NOT NULL,
  "ObjectName" VARCHAR(50) NOT NULL,
  "ObjectType" CHAR(1) NOT NULL,
  "Permission" CHAR(1) NOT NULL,
  CONSTRAINT "PK_Directive" PRIMARY KEY ("DirectiveId")
);

CREATE TABLE "File" (
  "FileId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "LocationId" INTEGER NOT NULL,
  "TenantId" INTEGER NOT NULL,
  "FilePath" VARCHAR(255),
  "FileName" VARCHAR(255),
  "DateUploaded" TIMESTAMP,
  "UploadedBy" INTEGER,
  CONSTRAINT "PK_Files" PRIMARY KEY ("FileId")
);

CREATE TABLE "HMenuItems" (
  "HMenuId" INTEGER NOT NULL,
  "HMenuTitle" VARCHAR(15) NOT NULL,
  "HMenuDescription" VARCHAR(50) NOT NULL,
  "URL" VARCHAR(255) NOT NULL,
  "Active" SMALLINT NOT NULL
);

CREATE TABLE "Location" (
  "LocationId" INTEGER NOT NULL,
  "RoomNum" VARCHAR(5) NOT NULL,
  "Address" VARCHAR(100) NOT NULL,
  "Suburb" VARCHAR(50) NOT NULL,
  "State" VARCHAR(20) NOT NULL,
  "PostCode" VARCHAR(10) NOT NULL,
  "Country" VARCHAR(50) NOT NULL,
  "StatusId" INTEGER NOT NULL,
  "TenantId" INTEGER NOT NULL,
  "ContractId" INTEGER NOT NULL,
  "LeaseStartDate" TIMESTAMP NOT NULL,
  "LeaseEndDate" TIMESTAMP NOT NULL,
  "Charges" DECIMAL(18,2) NOT NULL,
  "NextAction" VARCHAR(50) NOT NULL,
  "NextActionDate" TIMESTAMP NOT NULL,
  "LastReceiptNumber" INTEGER,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  "LastUpdated" TIMESTAMP NOT NULL,
  "LastUpdatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_Location" PRIMARY KEY ("LocationId")
);

CREATE TABLE "LocationStatus" (
  "StatusId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "StatusName" VARCHAR(20) NOT NULL,
  CONSTRAINT "PK_Status" PRIMARY KEY ("StatusId")
);

CREATE TABLE "Manifest" (
  "ManifestId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "ManifestCategoryId" INTEGER NOT NULL,
  "VersionId" INTEGER NOT NULL,
  "Content" VARCHAR(500) NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_Manifest" PRIMARY KEY ("ManifestId")
);

CREATE TABLE "ManifestCategory" (
  "ManifestCategoryId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "ManifestCategory" VARCHAR(30) NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_ManifestCategory" PRIMARY KEY ("ManifestCategoryId")
);

CREATE TABLE "ManifestVersion" (
  "VersionId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "VersionName" CHAR(14) NOT NULL,
  "Release" SMALLINT NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_ManifestVersion" PRIMARY KEY ("VersionId")
);

CREATE TABLE "Note" (
  "NoteId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "LocationId" INTEGER NOT NULL,
  "TenantId" INTEGER NOT NULL,
  "ContractId" INTEGER NOT NULL,
  "NoteText" VARCHAR(500) NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_Note" PRIMARY KEY ("NoteId")
);

CREATE TABLE "Parameter" (
  "ParameterId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "ParameterName" VARCHAR(20) NOT NULL,
  "ParameterValue" VARCHAR(100) NOT NULL,
  CONSTRAINT "PK_Parameter" PRIMARY KEY ("ParameterId")
);

CREATE TABLE "PaymentInterval" (
  "PaymentIntervalId" INTEGER NOT NULL,
  "PaymentIntervalName" VARCHAR(20) NOT NULL,
  "Quantity" INTEGER NOT NULL,
  "Unit" VARCHAR(10) NOT NULL
);

CREATE TABLE "PaymentMethod" (
  "PaymentMethodId" INTEGER NOT NULL,
  "PaymentMethodName" VARCHAR(20) NOT NULL
);

CREATE TABLE "RentPayment" (
  "RentPaymentId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "ContractId" INTEGER NOT NULL,
  "LocationId" INTEGER NOT NULL,
  "TenantId" INTEGER NOT NULL,
  "PaymentOrder" INTEGER NOT NULL,
  "Type" CHAR(1) NOT NULL,
  "Description" VARCHAR(50),
  "Amount" DECIMAL(9,2),
  "DueDate" TIMESTAMP,
  "PaidAmount" DECIMAL(9,2),
  "PaidDate" TIMESTAMP,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  "LastUpdated" TIMESTAMP NOT NULL,
  "LastUpdatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_RentPayment" PRIMARY KEY ("RentPaymentId")
);

CREATE TABLE "RentReceiptBuffer" (
  "RentPaymentId" INTEGER NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  "LastUpdated" TIMESTAMP NOT NULL,
  "LastUpdatedBy" INTEGER NOT NULL
);

CREATE TABLE "Role" (
  "RoleID" INTEGER NOT NULL,
  "RoleName" VARCHAR(50) NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL
);

CREATE TABLE "Tenant" (
  "TenantId" INTEGER NOT NULL,
  "LocationId" INTEGER NOT NULL,
  "FirstName" VARCHAR(50) NOT NULL,
  "LastName" VARCHAR(50) NOT NULL,
  "Status" INTEGER NOT NULL,
  "DateOfBirth" TIMESTAMP NOT NULL,
  "DriverLicence" VARCHAR(20) NOT NULL,
  "MobilePhone" VARCHAR(20) NOT NULL,
  "WorkPhone" VARCHAR(20) NOT NULL,
  "ContractId" INTEGER NOT NULL,
  "ContractDate" TIMESTAMP NOT NULL,
  "LeaseStartDate" TIMESTAMP NOT NULL,
  "LeaseEndDate" TIMESTAMP NOT NULL,
  "LeasePeriod" DECIMAL(9,2) NOT NULL,
  "RenewTimes" INTEGER NOT NULL,
  "PaymentIntervalId" INTEGER NOT NULL,
  "PaymentMethodId" INTEGER NOT NULL,
  "BSB" VARCHAR(10) NOT NULL,
  "AccountNumber" VARCHAR(20) NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  "LastUpdated" TIMESTAMP,
  "LastUpdatedBy" INTEGER,
  CONSTRAINT "PK_Tenant" PRIMARY KEY ("TenantId")
);

CREATE TABLE "Transaction" (
  "TransactionId" INTEGER NOT NULL /* identity in SQL Server; create Progress sequence or identity strategy */,
  "TransactionDate" TIMESTAMP NOT NULL,
  "LocationId" INTEGER NOT NULL,
  "TenantId" INTEGER NOT NULL,
  "ContractId" INTEGER NOT NULL,
  "TransactionTypeId" INTEGER NOT NULL,
  "TransactionAmount" DECIMAL(18,2) NOT NULL,
  "TransactionMethodId" INTEGER NOT NULL,
  "BSB" VARCHAR(10) NOT NULL,
  "AccountNumber" VARCHAR(20) NOT NULL,
  "BankName" VARCHAR(30) NOT NULL,
  "ChequeNumber" VARCHAR(20) NOT NULL,
  "Hold" SMALLINT NOT NULL,
  "ReceiptNumber" VARCHAR(20) NOT NULL,
  "Comments" VARCHAR(200) NOT NULL,
  "Processed" SMALLINT NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  CONSTRAINT "PK_Transaction" PRIMARY KEY ("TransactionId")
);

CREATE TABLE "TransactionType" (
  "TransactionTypeId" INTEGER NOT NULL,
  "TransactionTypeName" VARCHAR(50) NOT NULL,
  "DebitCredit" CHAR(1) NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  "LastUpdated" TIMESTAMP,
  "LastUpdatedBy" INTEGER,
  CONSTRAINT "PK_TransactionType" PRIMARY KEY ("TransactionTypeId")
);

CREATE TABLE "User" (
  "UserId" INTEGER NOT NULL,
  "LoginId" VARCHAR(10) NOT NULL,
  "FirstName" VARCHAR(20) NOT NULL,
  "LastName" VARCHAR(20) NOT NULL,
  "Pwd" VARCHAR(50) NOT NULL,
  "Salt" VARCHAR(4) NOT NULL,
  "Status" INTEGER NOT NULL,
  "RoleId" INTEGER NOT NULL,
  "PhoneNumber" VARCHAR(20) NOT NULL,
  "LastUpdated" TIMESTAMP NOT NULL,
  "LastUpdatedBy" INTEGER NOT NULL,
  "CreatedDate" TIMESTAMP NOT NULL,
  "CreatedBy" INTEGER NOT NULL,
  "LastLogin" TIMESTAMP NOT NULL,
  CONSTRAINT "PK_Operator" PRIMARY KEY ("UserId")
);

CREATE TABLE "VMenuItems" (
  "VMenuId" INTEGER NOT NULL,
  "HMenuId" INTEGER NOT NULL,
  "VMenuValue" VARCHAR(20) NOT NULL,
  "VMenuTitle" VARCHAR(30) NOT NULL,
  "VMenuDescription" VARCHAR(50) NOT NULL,
  "Active" SMALLINT NOT NULL,
  CONSTRAINT "PK_VMenuItems" PRIMARY KEY ("VMenuId")
);

CREATE INDEX "IX_FileLocationId" ON "File" ("LocationId");
CREATE INDEX "IX_FileTenantId" ON "File" ("TenantId");
CREATE INDEX "IX_NoteContractId" ON "Note" ("ContractId");
CREATE INDEX "IX_NoteLocationId" ON "Note" ("LocationId");
CREATE INDEX "IX_NoteTenantId" ON "Note" ("TenantId");
CREATE INDEX "IX_TransactionContractId" ON "Transaction" ("ContractId");
CREATE INDEX "IX_TransactionDate" ON "Transaction" ("TransactionDate");
CREATE INDEX "IX_TransactionLocationId" ON "Transaction" ("LocationId");
CREATE INDEX "IX_TransactionTenantId" ON "Transaction" ("TenantId");
CREATE INDEX "IX_Operator_UserId" ON "User" ("LoginId");
CREATE INDEX "IX_VMenuItems" ON "VMenuItems" ("VMenuId");
