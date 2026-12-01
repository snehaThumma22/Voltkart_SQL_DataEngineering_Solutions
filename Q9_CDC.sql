USE Voltkart;
GO

--Exploring the tables needed for fetching the product and cdc product information
SELECT TOP 1* FROM dbo.dim_product;
SELECT TOP 1* FROM dbo.cdc_product_changes;

--Number of rows in source table: dim_product
SELECT COUNT(*) FROM dbo.dim_product; -- 400 rows

--Number of rows for each operation I, U, D.
SELECT operation, 
	   COUNT(*) AS count
FROM dbo.cdc_product_changes
GROUP BY operation; -- I: 10, U: 20, D: 5

--Number of existing products in cdc table
SELECT COUNT(*) AS matched_products
FROM dbo.cdc_product_changes AS cdc
WHERE EXISTS (SELECT 1 FROM dbo.dim_product AS p
			  WHERE p.product_id = cdc.product_id); --25 matched products

--Number of new products in cdc table
SELECT COUNT(*) AS unmatched_products
FROM dbo.cdc_product_changes AS cdc
WHERE NOT EXISTS (SELECT 1 FROM dbo.dim_product AS p
			  WHERE p.product_id = cdc.product_id); -- 10 unmatched products


SELECT COUNT(DISTINCT product_id) AS unique_products
FROM dbo.cdc_product_changes;

--FK 
EXEC sp_fkeys @pktable_name = 'dim_product',
              @pktable_owner = 'dbo'; -- no FK references to product table

SELECT COUNT(c.product_id)
FROM dbo.cdc_product_changes AS c
JOIN dbo.fact_order_items AS f
ON c.product_id = f.product_id
WHERE c.operation = 'D'
GROUP BY c.product_id; 

--Before Merge
SELECT * 
FROM dbo.dim_product
WHERE product_id = 900171 OR product_id = 900033;

BEGIN TRANSACTION;
--Upsert
MERGE INTO dbo.dim_product AS tgt
USING dbo.cdc_product_changes AS src
ON tgt.product_id = src.product_id

WHEN MATCHED AND src.operation = 'U'
THEN UPDATE SET 
	tgt.product_name = src.product_name,
	tgt.category_id = src.category_id,
	tgt.unit_price = src.unit_price,
	tgt.unit_cost = src.unit_cost,
	tgt.launch_date = src.launch_date
WHEN MATCHED AND src.operation = 'D'
THEN DELETE
WHEN NOT MATCHED BY TARGET
AND src.operation = 'I'
THEN INSERT(product_id,
			product_name,
			category_id,
			unit_price,
			unit_cost,
			launch_date)
	VALUES(src.product_id,
		   src.product_name,
		   src.category_id,
		   src.unit_price,
		   src.unit_cost,
		   src.launch_date)
OUTPUT $action AS operation_performed,
       inserted.product_id AS inserted_id,
       deleted.product_id AS deleted_id;


--After merge
SELECT * 
FROM dbo.dim_product
WHERE product_id = 900171 OR product_id = 900033; -- 900033 deleted

SELECT * 
FROM dbo.cdc_product_changes
WHERE product_id = 900171 OR product_id = 900033;

--Idempotency test
SELECT COUNT(*)  
FROM dbo.dim_product; -- 405 rows

COMMIT;
SELECT @@TRANCOUNT;
