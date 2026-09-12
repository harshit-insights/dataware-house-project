/*
--======================================================
-- DDL SCRIPT: Create Gold Views
--======================================================
Script Purpose: This script creates views for the gold layer in the datawarehouse.
The gold layer represents the final dimension and fact tables (Star Schema).

usage: 
-- These viws can be queried directly for anlytics and reporting.
*/


--======================================================
-- Create dim table : gold.dim_customers
--======================================================
IF OBJECT_ID('gold.dim_customers', 'V') IS NOT NULL
  DROP VIEW gold.dim_customers;
GO
CREATE VIEW gold.dim_customers AS
Select
	ROW_NUMBER() OVER (ORDER BY cst_id) AS  customer_key,
	ci.cst_id AS customer_id,
	ci.cst_key AS customer_number,
	ci.cst_firstname  AS first_name,
	ci.cst_lastname AS last_name,
	cl.cntry AS country,
	ci.cst_marital_status AS marital_status,
	CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr -- CRM is the master for gender info.
		 ELSE COALESCE(ca.gen, 'n/a')
	END  AS gender,
	ca.bdate AS birth_date,
	ci.cst_create_date AS create_date
From silver.crm_cust_info AS ci
LEFT JOIN silver.erp_cust_az12 ca
ON ci.cst_key = ca.cid 
LEFT JOIN silver.erp_loc_a101 cl
ON ci.cst_key = cl.cid
GO
  
--======================================================
-- Create dim table : gold.dim_product
--======================================================
IF OBJECT_ID('old.dim_product', 'V') IS NOT NULL
  DROP VIEW gold.dim_product;
GO
CREATE VIEW gold.dim_product AS
SELECT
	ROW_NUMBER() OVER (ORDER BY pn.prd_start_dt, pn.prd_key) AS prd_key,
	pn.prd_id AS product_id,
	pn.prd_key AS product_number,
	pn.prd_nm AS product_name,
	pn.prd_cost AS product_cost,
	pn.prd_line AS product_line,
	pn.cat_id AS category_id,
	pc.cat AS category,
	pc.subcat AS sub_category,
	pn.prd_start_dt AS start_date,
	pc.maintenance
FROM silver.crm_prod_info  AS pn
LEFT JOIN silver.erp_px_cat_g1v2 AS pc
ON pn.cat_id = pc.cid
WHERE prd_end_dt IS NULL -- FILTER OUT ALL HISTORICAL DATA
GO
  
--======================================================
-- Create Fact table : gold.fact_sales
--======================================================
IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
  DROP VIEW gold.fact_sales;
GO
  
CREATE VIEW gold.fact_sales AS
Select
	si.sls_ord_num AS order_number,
	pr.prd_key,
	cu.customer_key,
	si.sls_order_dt AS order_date,
	si.sls_ship_dt AS shipping_date,
	si.sls_due_dt AS due_date,
	si.sls_price AS price,
	si.sls_quantity AS quantity,
	si.sls_sales AS sales
FROM silver.crm_sales_info as si
LEFT JOIN gold.dim_product as pr
	ON si.sls_prd_key = pr.product_number
LEFT JOIN gold.dim_customers as cu
	ON si.sls_cust_id = cu.customer_id
