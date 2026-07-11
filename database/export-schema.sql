/*
  Realty schema inventory.

  Run after attaching the Realty database. Save the results for migration review.
*/

USE [Realty];
GO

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
  c.is_identity AS IsIdentity
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.columns c ON c.object_id = t.object_id
JOIN sys.types ty ON ty.user_type_id = c.user_type_id
ORDER BY s.name, t.name, c.column_id;
GO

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
GO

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
GO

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
GO

SELECT
  s.name AS SchemaName,
  t.name AS TableName,
  SUM(p.rows) AS RowCount
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY SUM(p.rows) DESC, s.name, t.name;
GO

