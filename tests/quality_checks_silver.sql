/*
===============================================================================
Quality Checks

Data quality check in bronze tables to load data from bronze to silver.
Check data quality in silver tables after loading.
===============================================================================
Script Purpose:
    This script performs various quality checks for data consistency, accuracy,
    and standardization across the 'silver' layer. It includes checks for:
    - Null or duplicate primary keys.
    - Unwanted spaces in string fields.
    - Data standardization and consistency.
    - Invalid date ranges and orders.
    - Data consistency between related fields.

Usage Notes:
    - Run these checks after data loading Silver Layer.
    - Investigate and resolve any discrepancies found during the checks.
===============================================================================
*/

--- crm_cust_info ---
/*
Check for nulls or duplications in primary key
*/

SELECT cst_id, COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR (cst_id IS NULL) -- to find NULL when it exists only once in this column

/*
Check unwanted spaces in strings
*/
SELECT cst_firstname  -- gndr usw
FROM silver.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)

/*
Data standardization & consistency
*/
SELECT DISTINCT cst_marital_status --cst_gndr
FROM silver.crm_cust_info

SELECT *
FROM silver.crm_cust_info

-- ==========================================
--- crm_prd_info ---
SELECT *
FROM bronze.crm_prd_info

SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('bronze.crm_prd_info') 

/*
Check for nulls or duplications in primary key
*/
SELECT prd_id, COUNT(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR (prd_id IS NULL)

/*
Check unwanted spaces in strings
*/
SELECT prd_nm
FROM bronze.crm_prd_info
WHERE prd_nm != TRIM(prd_nm)

/*
Check for nulls or negative numbers
*/
SELECT prd_cost
FROM bronze.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL

/*
Data standardization & consistency
*/
SELECT distinct prd_line FROM bronze.crm_prd_info

/*
Check for Invalid Date Orders
(End date must not be earlier than the start date)
*/
SELECT * FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt

SELECT
	prd_id,
	prd_key,
	prd_nm,
	prd_start_dt,
	prd_end_dt,
	LEAD(prd_start_dt, 1) OVER (
        PARTITION BY prd_key
        ORDER BY prd_start_dt)-1 AS prd_end_dt_test
FROM bronze.crm_prd_info
WHERE prd_key IN ('AC-HE-HL-U509-R', 'AC-HE-HL-U509')

-- Data quality check for the inserted silver.crm_prd_info table
SELECT prd_id, COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR (prd_id IS NULL)

SELECT prd_nm
FROM silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm)

SELECT prd_cost
FROM silver.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL

SELECT distinct prd_line FROM silver.crm_prd_info

SELECT * FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt

SELECT * FROM silver.crm_prd_info

-- ==========================================
--- crm_sales_details ---
/*
Check unwanted spaces in strings
*/
SELECT sls_ord_num
FROM bronze.crm_sales_details
WHERE sls_ord_num != TRIM(sls_ord_num)

/*
Check for Invalid Date Orders for 
3 columns; sls_order_dt, sls_ship_dt, sls_due_dt
*/
SELECT NULLIF(sls_ship_dt, 0) sls_ship_dt
FROM bronze.crm_sales_details
WHERE sls_ship_dt <= 0 
	OR LEN(sls_ship_dt) != 8
	-- Check for outliers by validating the boundaries of the date range
	OR sls_ship_dt > 20500101
	OR sls_ship_dt < 19000101

SELECT * 
FROM bronze.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt

/*
Check Data Consistency: Between Sales, Quantity and Price
Our business rule here
>> Sales = Quantity * Price
>> Values must not be NULL, zero, or negative.

-- Assume that we have talked to related people, and decide rules:
-- If Sales is negative, NULL or zero, derive it using Quantity and Price.
-- If Price is NULL or zero, calculate it using Sales and Quantity.
-- IF Price is negative, convert it to a positive value.
*/
SELECT 
	CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
		THEN sls_quantity * ABS(sls_price)
		ELSE sls_sales
	END AS sls_sales,	
	sls_quantity,
	CASE WHEN sls_price IS NULL OR sls_price <= 0 
		THEN sls_sales / NULLIF(sls_quantity, 0)
		ELSE sls_price
	END AS sls_price
FROM bronze.crm_sales_details
/*
WHERE sls_sales != sls_quantity * sls_price
	OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
	OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0

ORDER BY sls_sales, sls_quantity, sls_price
*/

SELECT *
FROM silver.crm_sales_details

--- erp_cust_az12 ---

SELECT * FROM bronze.erp_cust_az12 WHERE cid NOT LIKE 'NASAW%';

SELECT * FROM [silver].[crm_cust_info];

/*
Identify out of range dates
*/
SELECT DISTINCT bdate 
FROM silver.erp_cust_az12 
WHERE bdate < '1924-01-01' OR bdate > GETDATE();

/*
Data standardization & consistency
*/
SELECT DISTINCT gen,
CASE WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
	WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
	ELSE 'n/a'
END AS gen
FROM bronze.erp_cust_az12 

SELECT 
	DISTINCT gen
FROM silver.erp_cust_az12 

SELECT *
FROM silver.erp_cust_az12 

--- erp_loc_a101 ---
SELECT *
FROM bronze.erp_loc_a101;

SELECT cst_key
FROM silver.crm_cust_info;

/*
Data standardization & consistency
*/
SELECT 
	DISTINCT cntry
FROM silver.erp_loc_a101;

--- erp_px_cat_g1v2 ---
SELECT 
	[id],
	cat,
	subcat,
	maintenance
FROM bronze.erp_px_cat_g1v2;

/*
Check for unwanted spaces
*/
SELECT 
	[id],
	cat,
	subcat,
	maintenance
FROM bronze.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)

/*
Data standardization & consistency
*/
SELECT 
	DISTINCT maintenance 
FROM bronze.erp_px_cat_g1v2

SELECT *
FROM silver.erp_px_cat_g1v2
