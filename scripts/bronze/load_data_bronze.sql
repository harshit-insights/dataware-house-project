/*
=====================================================================
Stored Procedure: Lod Bronze Layer (Source -> Bronze)
=====================================================================
Script Purpose : 
          This stored procedure loads data into the 'bronze' schema from external csv files.
          It performthe following action:
          - Truncate the bronze tables before loading data.
          - Uses the 'Bulk insert' commond to load the data fom csv files to bronze tables.

Parameters:
 none.
This stored procedure does not acept any parameters o retur ny values.

Usage Example : 
      EXEC bronze.load_bronze;
====================================================================
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze AS 
BEGIN
	DECLARE @Start_time DATETIME , @end_time DATETIME, @batch_start_time DATETIME , @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
			PRINT'---------------------------------------------'
			PRINT 'LOADING CRM TABLE'
			PRINT'---------------------------------------------'
			-- 1.Inserting data in TABLE bronze.crm_cust_info:
			SET @Start_time = GETDATE();
				PRINT '>> Truncating Table : bronze.crm_cust_info'
				TRUNCATE TABLE bronze.crm_cust_info;
				PRINT '>> Inserting Data Into : bronze.crm_cust_info'
				BULK INSERT bronze.crm_cust_info
				FROM 'C:\Users\HARSHIT TIWARI\Desktop\Dataware house peroject\datasets\source_crm\cust_info.csv'
				WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				TABLOCK
				);
			SET @end_time = GETDATE();
			PRINT '>> LOAD DURATION :' + CAST(DATEDIFF(SECOND, @Start_time, @end_time) AS NVARCHAR) + 'SECONDS';
			PRINT '--------------------------------------------------'

			--2. Inserting data in TABLE bronze.crm_prod_info:
			SET @Start_time = GETDATE();
				PRINT '>> Truncating Table : bronze.crm_prod_info'
				TRUNCATE TABLE bronze.crm_prod_info;
				PRINT '>> Inserting Data Into : bronze.crm_prod_info'
				BULK INSERT bronze.crm_prod_info
				FROM 'C:\Users\HARSHIT TIWARI\Desktop\Dataware house peroject\datasets\source_crm\prd_info.csv'
				WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				TABLOCK
				);
			SET @end_time = GETDATE();
			PRINT '>> LOAD DURATION :' + CAST(DATEDIFF(SECOND, @Start_time, @end_time) AS NVARCHAR) + 'SECONDS';
			PRINT '--------------------------------------------------'

			-- 3.Inserting data in TABLE bronze.crm_sales_info:
			SET @Start_time = GETDATE();
				PRINT '>> Truncating Table : bronze.crm_sales_info'
				TRUNCATE TABLE bronze.crm_sales_info;
				PRINT '>> Inserting Data Into : bronze.crm_sales_info'
				BULK INSERT bronze.crm_sales_info
				FROM 'C:\Users\HARSHIT TIWARI\Desktop\Dataware house peroject\datasets\source_crm\sales_details.csv'
				WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				TABLOCK
				);
			SET @end_time = GETDATE();
			PRINT '>> LOAD DURATION :' + CAST(DATEDIFF(SECOND, @Start_time, @end_time) AS NVARCHAR) + 'SECONDS';
			PRINT '--------------------------------------------------'

			PRINT'---------------------------------------------'
			PRINT 'LOADING ERP TABLE'
			PRINT'---------------------------------------------'
			-- 4.Inserting data in TABLE bronze.erp_cust_az12:
			SET @Start_time = GETDATE();
				PRINT '>> Truncating Table : bronze.erp_cust_az12'
				TRUNCATE TABLE bronze.erp_cust_az12;
				PRINT '>> Inserting Data Into : bronze.erp_cust_az12'
				BULK INSERT bronze.erp_cust_az12
				FROM 'C:\Users\HARSHIT TIWARI\Desktop\Dataware house peroject\datasets\source_erp\CUST_AZ12.csv'
				WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				TABLOCK
				);
			SET @end_time = GETDATE();
			PRINT '>> LOAD DURATION :' + CAST(DATEDIFF(SECOND, @Start_time, @end_time) AS NVARCHAR) + 'SECONDS';
			PRINT '--------------------------------------------------'

			-- 5.Inserting data in TABLE bronze.erp_loc_a101:
			SET @Start_time = GETDATE();
				PRINT '>> Truncating Table : bronze.erp_loc_a101'
				TRUNCATE TABLE bronze.erp_loc_a101;
				PRINT '>> Inserting Data Into : bronze.erp_loc_a101'
				BULK INSERT bronze.erp_loc_a101
				FROM 'C:\Users\HARSHIT TIWARI\Desktop\Dataware house peroject\datasets\source_erp\LOC_A101.csv'
				WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				TABLOCK
				);
			SET @end_time = GETDATE();
			PRINT '>> LOAD DURATION :' + CAST(DATEDIFF(SECOND, @Start_time, @end_time) AS NVARCHAR) + 'SECONDS';
			PRINT '--------------------------------------------------'

			-- 6.Inserting data in TABLE bronze.erp_px_cat_g1v2:
			SET @Start_time = GETDATE();
				PRINT '>> Truncating Table : bronze.erp_px_cat_g1v2'
				TRUNCATE TABLE bronze.erp_px_cat_g1v2;
				PRINT '>> Inserting Data Into : bronze.erp_px_cat_g1v2'
				BULK INSERT bronze.erp_px_cat_g1v2
				FROM 'C:\Users\HARSHIT TIWARI\Desktop\Dataware house peroject\datasets\source_erp\PX_CAT_G1V2.csv'
				WITH (
				FIRSTROW = 2,
				FIELDTERMINATOR = ',',
				TABLOCK
				);
			SET @end_time = GETDATE();
			PRINT '>> LOAD DURATION :' + CAST(DATEDIFF(SECOND, @Start_time, @end_time) AS NVARCHAR) + 'SECONDS';
			PRINT '--------------------------------------------------'

		SET @batch_end_time = GETDATE();
		PRINT '======================================================'
		PRINT 'LOADING BRONZE LAYER IS COMPLETED'
		PRINT '>> - TOTAL LOAD DURATION' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + 'SECONDS';
		PRINT '======================================================'
	END TRY
	BEGIN CATCH 
		PRINT '====================================================='
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER '
		PRINT 'Error Message' + ERROR_MESSAGE();
		PRINT 'Error Message' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error Message' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '====================================================='
	END CATCH
END
