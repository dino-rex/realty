param(
  [string]$Server = "localhost\SQLEXPRESS",
  [string]$Database = "Realty",
  [string]$OutputDir = ".\schema-export",
  [string]$MdfPath = "..\..\database-intake\Realty.mdf",
  [string]$LdfPath = "..\..\database-intake\Realty.ldf"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Data

$MdfPath = (Resolve-Path -LiteralPath $MdfPath).Path
$LdfPath = (Resolve-Path -LiteralPath $LdfPath).Path
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

function Invoke-Query {
  param([string]$ConnectionString, [string]$Sql)

  $connection = New-Object System.Data.SqlClient.SqlConnection $ConnectionString
  $command = $connection.CreateCommand()
  $command.CommandTimeout = 120
  $command.CommandText = $Sql
  $adapter = New-Object System.Data.SqlClient.SqlDataAdapter $command
  $table = New-Object System.Data.DataTable
  [void]$adapter.Fill($table)
  $connection.Close()
  return $table
}

function Invoke-NonQuery {
  param([string]$ConnectionString, [string]$Sql)

  $connection = New-Object System.Data.SqlClient.SqlConnection $ConnectionString
  $command = $connection.CreateCommand()
  $command.CommandTimeout = 120
  $command.CommandText = $Sql
  $connection.Open()
  [void]$command.ExecuteNonQuery()
  $connection.Close()
}

$masterConnection = "Server=$Server;Database=master;Integrated Security=SSPI;Encrypt=False;TrustServerCertificate=True;Connection Timeout=15"
$databaseConnection = "Server=$Server;Database=$Database;Integrated Security=SSPI;Encrypt=False;TrustServerCertificate=True;Connection Timeout=15"

$attachSql = @"
IF DB_ID(N'$Database') IS NULL
BEGIN
  CREATE DATABASE [$Database]
  ON
    (FILENAME = N'$MdfPath'),
    (FILENAME = N'$LdfPath')
  FOR ATTACH;
END
"@

Invoke-NonQuery $masterConnection $attachSql

$queries = @{
  "00-server.csv" = "SELECT SYSTEM_USER AS SystemUser, @@SERVERNAME AS ServerName, @@VERSION AS Version, DB_NAME() AS DatabaseName;"
  "01-tables-columns.csv" = @"
SELECT
  s.name AS SchemaName,
  t.name AS TableName,
  c.column_id AS ColumnOrder,
  c.name AS ColumnName,
  ty.name AS SqlType,
  c.max_length AS MaxLength,
  c.precision AS [Precision],
  c.scale AS Scale,
  c.is_nullable AS IsNullable,
  c.is_identity AS IsIdentity,
  dc.definition AS DefaultDefinition
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.columns c ON c.object_id = t.object_id
JOIN sys.types ty ON ty.user_type_id = c.user_type_id
LEFT JOIN sys.default_constraints dc ON dc.parent_object_id = c.object_id AND dc.parent_column_id = c.column_id
ORDER BY s.name, t.name, c.column_id;
"@
  "02-primary-keys.csv" = @"
SELECT
  s.name AS SchemaName,
  t.name AS TableName,
  kc.name AS PrimaryKeyName,
  ic.key_ordinal AS KeyOrder,
  c.name AS ColumnName
FROM sys.key_constraints kc
JOIN sys.tables t ON t.object_id = kc.parent_object_id
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.index_columns ic ON ic.object_id = kc.parent_object_id AND ic.index_id = kc.unique_index_id
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE kc.type = 'PK'
ORDER BY s.name, t.name, ic.key_ordinal;
"@
  "03-foreign-keys.csv" = @"
SELECT
  fk.name AS ForeignKeyName,
  OBJECT_SCHEMA_NAME(fk.parent_object_id) AS ChildSchema,
  OBJECT_NAME(fk.parent_object_id) AS ChildTable,
  COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS ChildColumn,
  OBJECT_SCHEMA_NAME(fk.referenced_object_id) AS ParentSchema,
  OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
  COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ParentColumn
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
ORDER BY ChildSchema, ChildTable, ForeignKeyName;
"@
  "04-indexes.csv" = @"
SELECT
  s.name AS SchemaName,
  t.name AS TableName,
  i.name AS IndexName,
  i.type_desc AS IndexType,
  i.is_unique AS IsUnique,
  ic.key_ordinal AS KeyOrder,
  c.name AS ColumnName
FROM sys.indexes i
JOIN sys.tables t ON t.object_id = i.object_id
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.name IS NOT NULL
ORDER BY s.name, t.name, i.name, ic.key_ordinal, ic.index_column_id;
"@
  "05-programmable-objects.csv" = @"
SELECT
  s.name AS SchemaName,
  o.name AS ObjectName,
  o.type_desc AS ObjectType,
  p.parameter_id AS ParameterOrder,
  p.name AS ParameterName,
  TYPE_NAME(p.user_type_id) AS SqlType,
  p.max_length AS MaxLength,
  p.precision AS [Precision],
  p.scale AS Scale,
  p.is_output AS IsOutput
FROM sys.objects o
JOIN sys.schemas s ON s.schema_id = o.schema_id
LEFT JOIN sys.parameters p ON p.object_id = o.object_id
WHERE o.type IN ('P', 'V', 'FN', 'IF', 'TF')
ORDER BY s.name, o.type_desc, o.name, p.parameter_id;
"@
  "06-row-counts.csv" = @"
SELECT
  s.name AS SchemaName,
  t.name AS TableName,
  SUM(p.rows) AS TableRowCount
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY SUM(p.rows) DESC, s.name, t.name;
"@
}

foreach ($name in $queries.Keys) {
  $table = Invoke-Query $databaseConnection $queries[$name]
  $table | Export-Csv -NoTypeInformation -Path (Join-Path $OutputDir $name)
}

$definitions = Invoke-Query $databaseConnection @"
SELECT
  s.name AS SchemaName,
  o.name AS ObjectName,
  o.type_desc AS ObjectType,
  m.definition
FROM sys.sql_modules m
JOIN sys.objects o ON o.object_id = m.object_id
JOIN sys.schemas s ON s.schema_id = o.schema_id
WHERE o.type IN ('P', 'V', 'FN', 'IF', 'TF')
ORDER BY s.name, o.type_desc, o.name;
"@

$definitionPath = Join-Path $OutputDir "07-object-definitions.sql"
$chunks = foreach ($row in @($definitions)) {
  "-- $($row["SchemaName"]).$($row["ObjectName"]) [$($row["ObjectType"])]"
  $row["definition"]
  "GO"
  ""
}
$chunks | Set-Content -Path $definitionPath -Encoding UTF8

Write-Host "Full schema export complete: $((Resolve-Path $OutputDir).Path)"
