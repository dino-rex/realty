param(
  [string]$SchemaCsv = ".\schema-export\01-tables-columns.csv",
  [string]$PrimaryKeyCsv = ".\schema-export\02-primary-keys.csv",
  [string]$IndexCsv = ".\schema-export\04-indexes.csv",
  [string]$OutputPath = ".\progress-openedge-ddl.sql"
)

$ErrorActionPreference = "Stop"

$columns = Import-Csv -LiteralPath $SchemaCsv | Where-Object { $_.TableName -ne "dtproperties" }
$primaryKeys = Import-Csv -LiteralPath $PrimaryKeyCsv | Where-Object { $_.TableName -ne "dtproperties" }
$indexes = Import-Csv -LiteralPath $IndexCsv | Where-Object { $_.TableName -ne "dtproperties" }

function Quote-Name {
  param([string]$Name)
  '"' + $Name.Replace('"', '""') + '"'
}

function Convert-Type {
  param($Column)

  $type = $Column.SqlType.ToLowerInvariant()
  $maxLength = [int]$Column.MaxLength
  $precision = [int]$Column.Precision
  $scale = [int]$Column.Scale

  switch ($type) {
    "int" { "INTEGER"; break }
    "bigint" { "BIGINT"; break }
    "smallint" { "SMALLINT"; break }
    "tinyint" { "SMALLINT"; break }
    "bit" { "SMALLINT"; break }
    "datetime" { "TIMESTAMP"; break }
    "smalldatetime" { "TIMESTAMP"; break }
    "date" { "DATE"; break }
    "decimal" { "DECIMAL($precision,$scale)"; break }
    "numeric" { "DECIMAL($precision,$scale)"; break }
    "money" { "DECIMAL(19,4)"; break }
    "char" { "CHAR($maxLength)"; break }
    "nchar" { "CHAR($([Math]::Max(1, $maxLength / 2)))"; break }
    "varchar" {
      if ($maxLength -lt 1 -or $maxLength -gt 31995) { "LONG VARCHAR" } else { "VARCHAR($maxLength)" }
      break
    }
    "nvarchar" {
      $length = [Math]::Max(1, $maxLength / 2)
      if ($length -gt 31995) { "LONG VARCHAR" } else { "VARCHAR($length)" }
      break
    }
    "text" { "LONG VARCHAR"; break }
    "ntext" { "LONG VARCHAR"; break }
    "image" { "LONG VARBINARY"; break }
    "varbinary" { "VARBINARY($maxLength)"; break }
    default { "VARCHAR(255) /* TODO: map SQL Server type $($Column.SqlType) */"; break }
  }
}

$lines = @()
$lines += "-- Draft Progress OpenEdge SQL DDL generated from SQL Server schema."
$lines += "-- Review reserved words, identity/sequence behavior, and BIT/boolean mappings before production import."
$lines += ""

foreach ($tableGroup in ($columns | Group-Object TableName | Sort-Object Name)) {
  $tableName = $tableGroup.Name
  $lines += "CREATE TABLE $(Quote-Name $tableName) ("

  $columnLines = @()
  foreach ($column in ($tableGroup.Group | Sort-Object {[int]$_.ColumnOrder})) {
    $nullability = if ($column.IsNullable -eq "False") { " NOT NULL" } else { "" }
    $identity = if ($column.IsIdentity -eq "True") { " /* identity in SQL Server; create Progress sequence or identity strategy */" } else { "" }
    $columnLines += "  $(Quote-Name $column.ColumnName) $(Convert-Type $column)$nullability$identity"
  }

  $pkColumns = @($primaryKeys | Where-Object { $_.TableName -eq $tableName } | Sort-Object {[int]$_.KeyOrder})
  if ($pkColumns.Count -gt 0) {
    $pkName = $pkColumns[0].PrimaryKeyName
    $pkList = ($pkColumns | ForEach-Object { Quote-Name $_.ColumnName }) -join ", "
    $columnLines += "  CONSTRAINT $(Quote-Name $pkName) PRIMARY KEY ($pkList)"
  }

  $lines += ($columnLines -join ",`r`n")
  $lines += ");"
  $lines += ""
}

$seenIndexes = @{}
foreach ($indexGroup in ($indexes | Where-Object { $_.IndexName -and $_.IndexName -notlike "PK_*" } | Group-Object TableName,IndexName | Sort-Object Name)) {
  $first = $indexGroup.Group[0]
  $indexName = $first.IndexName
  if ($seenIndexes.ContainsKey($indexName)) { continue }
  $seenIndexes[$indexName] = $true
  $unique = if ($first.IsUnique -eq "True") { "UNIQUE " } else { "" }
  $columnList = ($indexGroup.Group | Sort-Object {[int]$_.KeyOrder} | ForEach-Object { Quote-Name $_.ColumnName }) -join ", "
  $lines += "CREATE ${unique}INDEX $(Quote-Name $indexName) ON $(Quote-Name $first.TableName) ($columnList);"
}

$lines | Set-Content -Path $OutputPath -Encoding UTF8
Write-Host "Progress DDL draft written: $((Resolve-Path $OutputPath).Path)"
