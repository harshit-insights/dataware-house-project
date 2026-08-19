
/*
WARNINGS:
        Running this script will drop the entire 'DataWarehouse' database if exists.
        all data in the database will be drop permanently deleted.
        Proceed with caution and ensure you have proper backups before running this script.
*/

-- Create Database 'DataWarehouse':

USE master;
Go
  
-- Drop and recreate the 'DataWarehouse' database: 
  IF EXISTS (Select 1 FROM sys.database where name = 'DataWarehouse')
  BEGIN 
       ALTER DATABASE DataWarehoue SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
       DROP DATABASE DataWarehouse;
END;
GO

-- Crete Database 'DataWarehouse':
CREATE DATABASE DataWarehouse;
GO
  
USE DataWarehouse;

-- CREATE SCHEMAS:
CREATE SCHEMA  bronze;
GO
  
CREATE SCHEMA  silver;
GO
  
CREATE SCHEMA  gold;
GO
