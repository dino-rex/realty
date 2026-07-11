param(
  [string]$Server = "localhost\SQLEXPRESS",
  [string]$Database = "Realty",
  [string]$OutputDir = ".\data-export"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Data

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$connectionString = "Server=$Server;Database=$Database;Integrated Security=SSPI;Encrypt=False;TrustServerCertificate=True;Connection Timeout=15"

function Invoke-Table {
  param([string]$Sql)

  $connection = New-Object System.Data.SqlClient.SqlConnection $connectionString
  $command = $connection.CreateCommand()
  $command.CommandTimeout = 120
  $command.CommandText = $Sql
  $adapter = New-Object System.Data.SqlClient.SqlDataAdapter $command
  $table = New-Object System.Data.DataTable
  [void]$adapter.Fill($table)
  $connection.Close()
  return ,$table
}

$tables = Invoke-Table @"
SELECT
  s.name AS SchemaName,
  t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.name <> 'dtproperties'
ORDER BY s.name, t.name;
"@

$manifest = @()

foreach ($row in @($tables)) {
  $schema = $row["SchemaName"]
  $table = $row["TableName"]
  $qualified = "[$schema].[$table]"
  $safeName = "$schema.$table.csv"
  $path = Join-Path $OutputDir $safeName

  $data = Invoke-Table "SELECT * FROM $qualified"
  if ($data.Rows.Count -eq 0) {
    $header = ($data.Columns | ForEach-Object { '"' + $_.ColumnName.Replace('"', '""') + '"' }) -join ","
    Set-Content -Path $path -Value $header
  } else {
    $data | Export-Csv -NoTypeInformation -Path $path
  }

  $manifest += [pscustomobject]@{
    SchemaName = $schema
    TableName = $table
    RowCount = $data.Rows.Count
    File = $safeName
  }
}

$manifest | Export-Csv -NoTypeInformation -Path (Join-Path $OutputDir "manifest.csv")
Write-Host "Data export complete: $((Resolve-Path $OutputDir).Path)"
