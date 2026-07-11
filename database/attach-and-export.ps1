param(
  [string]$Server = ".\SQLEXPRESS",
  [string]$Database = "Realty",
  [string]$MdfPath = "..\..\database-intake\Realty.mdf",
  [string]$LdfPath = "..\..\database-intake\Realty.ldf",
  [string]$OutputDir = ".\schema-export",
  [string]$SqlCmd = "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\SQLCMD.EXE"
)

$ErrorActionPreference = "Stop"

if (!(Test-Path -LiteralPath $SqlCmd)) {
  $cmd = Get-Command sqlcmd -ErrorAction SilentlyContinue
  if ($cmd) {
    $SqlCmd = $cmd.Source
  } else {
    throw "sqlcmd was not found. Install Microsoft sqlcmd or update -SqlCmd."
  }
}

$MdfPath = (Resolve-Path -LiteralPath $MdfPath).Path
$LdfPath = (Resolve-Path -LiteralPath $LdfPath).Path
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$attachSql = @"
USE [master];
IF DB_ID(N'$Database') IS NULL
BEGIN
  CREATE DATABASE [$Database]
  ON
    (FILENAME = N'$MdfPath'),
    (FILENAME = N'$LdfPath')
  FOR ATTACH;
END
"@

& $SqlCmd -S $Server -E -C -b -Q $attachSql

$exports = @(
  @{ Name = "00-server.txt"; Query = "SELECT @@SERVERNAME AS ServerName, @@VERSION AS Version;" },
  @{ Name = "01-tables-columns.csv"; Query = "SET NOCOUNT ON; SELECT s.name AS SchemaName,t.name AS TableName,c.column_id AS ColumnOrder,c.name AS ColumnName,ty.name AS SqlType,c.max_length AS MaxLength,c.precision AS [Precision],c.scale AS Scale,c.is_nullable AS IsNullable,c.is_identity AS IsIdentity FROM sys.tables t JOIN sys.schemas s ON s.schema_id=t.schema_id JOIN sys.columns c ON c.object_id=t.object_id JOIN sys.types ty ON ty.user_type_id=c.user_type_id ORDER BY s.name,t.name,c.column_id;" },
  @{ Name = "02-foreign-keys.csv"; Query = "SET NOCOUNT ON; SELECT fk.name AS ForeignKeyName,OBJECT_SCHEMA_NAME(fk.parent_object_id) AS ChildSchema,OBJECT_NAME(fk.parent_object_id) AS ChildTable,COL_NAME(fkc.parent_object_id,fkc.parent_column_id) AS ChildColumn,OBJECT_SCHEMA_NAME(fk.referenced_object_id) AS ParentSchema,OBJECT_NAME(fk.referenced_object_id) AS ParentTable,COL_NAME(fkc.referenced_object_id,fkc.referenced_column_id) AS ParentColumn FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id ORDER BY ChildSchema,ChildTable,ForeignKeyName;" },
  @{ Name = "03-programmable-objects.csv"; Query = "SET NOCOUNT ON; SELECT s.name AS SchemaName,o.name AS ObjectName,o.type_desc AS ObjectType,p.parameter_id AS ParameterOrder,p.name AS ParameterName,TYPE_NAME(p.user_type_id) AS SqlType,p.max_length AS MaxLength,p.precision AS [Precision],p.scale AS Scale,p.is_output AS IsOutput FROM sys.objects o JOIN sys.schemas s ON s.schema_id=o.schema_id LEFT JOIN sys.parameters p ON p.object_id=o.object_id WHERE o.type IN ('P','V','FN','IF','TF') ORDER BY s.name,o.type_desc,o.name,p.parameter_id;" },
  @{ Name = "04-row-counts.csv"; Query = "SET NOCOUNT ON; SELECT s.name AS SchemaName,t.name AS TableName,SUM(p.rows) AS RowCount FROM sys.tables t JOIN sys.schemas s ON s.schema_id=t.schema_id JOIN sys.partitions p ON p.object_id=t.object_id AND p.index_id IN (0,1) GROUP BY s.name,t.name ORDER BY SUM(p.rows) DESC,s.name,t.name;" },
  @{ Name = "05-object-definitions.sql"; Query = "SET NOCOUNT ON; SELECT CHAR(13)+CHAR(10)+'-- '+s.name+'.'+o.name+CHAR(13)+CHAR(10)+m.definition+CHAR(13)+CHAR(10)+'GO' FROM sys.sql_modules m JOIN sys.objects o ON o.object_id=m.object_id JOIN sys.schemas s ON s.schema_id=o.schema_id WHERE o.type IN ('P','V','FN','IF','TF') ORDER BY s.name,o.type_desc,o.name;" }
)

foreach ($export in $exports) {
  $outFile = Join-Path $OutputDir $export.Name
  & $SqlCmd -S $Server -E -C -b -d $Database -W -s "," -w 65535 -Q $export.Query -o $outFile
}

Write-Host "Schema export complete: $((Resolve-Path $OutputDir).Path)"
