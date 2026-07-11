/*
  Attach Phil's Realty SQL Server database.

  Run this in SQL Server Management Studio or sqlcmd as a SQL Server administrator.
  Update the file paths before running.
*/

USE [master];
GO

IF DB_ID(N'Realty') IS NOT NULL
BEGIN
  PRINT 'Database [Realty] is already attached.';
END
ELSE
BEGIN
  CREATE DATABASE [Realty]
  ON
    (FILENAME = N'C:\SqlData\Realty\Realty.mdf'),
    (FILENAME = N'C:\SqlData\Realty\Realty.ldf')
  FOR ATTACH;
END
GO

ALTER DATABASE [Realty] SET READ_COMMITTED_SNAPSHOT ON WITH ROLLBACK IMMEDIATE;
GO

USE [Realty];
GO

SELECT
  DB_NAME() AS DatabaseName,
  SERVERPROPERTY('ProductVersion') AS SqlServerVersion,
  SERVERPROPERTY('Edition') AS SqlServerEdition;
GO

