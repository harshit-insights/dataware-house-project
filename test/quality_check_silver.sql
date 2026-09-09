
--======================================================
-- 1. Quality check of bronze.crm_cust_info:
--======================================================

-- Check for nulls or duplicate in primary key.
-- Exception : No result. 

Select 
cst_id,
Count(*)
from bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL


-- CHECK THE UNWANTED SPACES:
-- Exception : No result.

SELECT cst_firstname
from bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname) 

SELECT cst_lastname
from bronze.crm_cust_info
WHERE cst_lastname != TRIM(cst_lastname) 

SELECT cst_gndr
from bronze.crm_cust_info
WHERE cst_gndr != TRIM(cst_gndr) 

SELECT cst_marital_status
from bronze.crm_cust_info
WHERE cst_marital_status != TRIM(cst_marital_status) 

-- Data standardization & Comsistency:
SELECT DISTINCT cst_gndr
from bronze.crm_cust_info

SELECT DISTINCT cst_marital_status
from bronze.crm_cust_info

--======================================================
-- 2. Quality check of broze.crm_prod_info:
--======================================================
select * from bronze.crm_prod_info

-- Check for nulls or duplicate in primary key.
-- Exception : No result. 

Select 
prd_id,
Count(*)
from bronze.crm_prod_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL

-- CHECK THE UNWANTED SPACES:
SELECT prd_nm
from bronze.crm_prod_info
WHERE prd_nm != TRIM(prd_nm) 

-- Check for nulls and negative no's:
Select prd_cost
FROM bronze.crm_prod_info
where prd_cost < 0 OR prd_cost IS NULL

-- Data standardization & Comsistency:
SELECT DISTINCT prd_line
from bronze.crm_prod_info

-- check for invlid date order:
select *
From bronze.crm_prod_info
where prd_end_dt < prd_start_dt
-- 1st.solution : swich end date with start date
-- issue : each recrd must has a start date.
-- 2nd.solution : end date = start date of the next record - 1.(correct)
-- use lead and lag:
SELECT 
    prd_id,
    prd_key,
    prd_nm,
    prd_start_dt,
    prd_end_dt,
    DATEADD(DAY, -1, LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)) AS prd_end_dt_test
FROM bronze.crm_prod_info
WHERE prd_key IN ('AC-HE-HL-U509-R', 'AC-HE-HL-U509')

--======================================================
-- 3. Quality check of broze.crm_sales_info:
--======================================================

-- Check for invalid dates:
select
NULLIF(sls_order_dt, 0) AS sls_order_dt
FROM bronze.crm_sales_info 
-- In this scenerio , the length of the date must be 8.
where sls_order_dt <= 0
-- In this scenerio , the length of the date must be 8.
OR LEN(sls_order_dt) != 8
-- chck for ouliers by validating the boundries of the date range.
OR sls_order_dt > 20500101
OR sls_order_dt < 19000101

-- check for invalid date orders:
-- Order date must always be earlier than the shipping date or due date:

Select 
* 
FROM bronze.crm_sales_info
where sls_order_dt > sls_ship_dt or sls_order_dt > sls_due_dt

-- Check data consistency : between sales, Quantity and price
-- >> Sales = Quntity * Price
-- >> Values must be not null, negative or zero.

select DISTINCT
    sls_sales AS old_sls_sales,
    sls_quantity,
    sls_price AS old_sls_price,
    CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
         THEN sls_quantity * ABS(sls_price)
         ELSE sls_sales
    END AS sls_sales,
    CASE WHEN sls_price IS NULL OR sls_price <= 0 
         THEN sls_sales/NULLIF(sls_quantity, 0)
         ELSE sls_price
    END  AS sls_price
FROM bronze.crm_sales_info
Where sls_sales!= sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0
ORDER BY sls_sales, sls_quantity, sls_price

--======================================================
-- 4. Quality check of bronze.erp_cust_az12:
--======================================================

-- identify out of range date:
SELECT DISTINCT
bdate
FROM bronze.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE()


--======================================================
-- 5. Quality check of bronze.erp_loc_a101:
--======================================================
SELECT 
	REPLACE(cid, '-', '') AS  cid
FROM bronze.erp_loc_a101

-- Data Standadization & consistency:
SELECT DISTINCT
cntry
FROM bronze.erp_loc_a101

--==============================================================================
-- 6. Quality check bronze.erp_px_cat_g1v2 :
--==============================================================================

SELECT
	cid ,
	cat ,
	subcat ,
	maintenance 
FROM bronze.erp_px_cat_g1v2

-- check for unwanted spaces :
select *
from bronze.erp_px_cat_g1v2
where cat!= TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)

-- Data Standardization & Consistency:
SELECT DISTINCT
maintenance
FROM bronze.erp_px_cat_g1v2
