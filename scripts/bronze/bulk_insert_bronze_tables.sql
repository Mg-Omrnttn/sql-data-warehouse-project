/*
buld inserts for 6 bronze tables
as stored proc
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME; -- use variables to major time
	BEGIN TRY
		PRINT 'Started ====='
		PRINT 'Loading bronze layer, csv from crm'

		SET @start_time = GETDATE();
	
		TRUNCATE TABLE bronze.crm_cust_info; -- removes every row from a table
		-- inserting all at once is faster than individual inserts
		BULK INSERT bronze.crm_cust_info
		FROM 'C:\sql\dwh_project\01_datasets\source_crm\cust_info.csv'
		WITH (
			FIRSTROW = 2, -- skil col names	
			FIELDTERMINATOR = ',',
			TABLOCK -- lock the table during loading
		);

		--select * from bronze.crm_cust_info;
		--select count(*) from bronze.crm_cust_info;

		TRUNCATE TABLE bronze.crm_prd_info;
		BULK INSERT bronze.crm_prd_info
		FROM 'C:\sql\dwh_project\01_datasets\source_crm\prd_info.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK 
		);

		TRUNCATE TABLE bronze.crm_sales_details;
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\sql\dwh_project\01_datasets\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK 
		);

		PRINT 'Loading bronze layer, csv from erp'

		TRUNCATE TABLE bronze.erp_cust_az12;
		BULK INSERT bronze.erp_cust_az12
		FROM 'C:\sql\dwh_project\01_datasets\source_erp\CUST_AZ12.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK 
		);

		TRUNCATE TABLE bronze.erp_loc_a101;
		BULK INSERT bronze.erp_loc_a101
		FROM 'C:\sql\dwh_project\01_datasets\source_erp\loc_a101.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK 
		);

		TRUNCATE TABLE bronze.erp_px_cat_g1v2;
		BULK INSERT bronze.erp_px_cat_g1v2
		FROM 'C:\sql\dwh_project\01_datasets\source_erp\PX_CAT_G1V2.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK 
		);

		SET @end_time = GETDATE();

		PRINT 'Load duration in seconds: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR)

		PRINT '===== End'
	END TRY
	BEGIN CATCH
		PRINT '! Error occured during loading. Error message: ' + ERROR_MESSAGE() + ', Nr: ' + CAST(ERROR_NUMBER() AS NVARCHAR) + ' !'
	END CATCH
END

-- EXEC bronze.load_bronze -- comment out when exectute
