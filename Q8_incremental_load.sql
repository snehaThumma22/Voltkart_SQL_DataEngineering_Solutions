USE Voltkart;
GO

--Exploring the tables needed for fetching the order and staging orders information
SELECT TOP 1* FROM dbo.fact_orders;
SELECT TOP 1* FROM dbo.stg_orders_incr;

--Number of rows in the target table: fact_orders
SELECT COUNT(*) AS total_rows
FROM dbo.fact_orders; -- 30,000 rows
--Number of rows in the source table: stg_orders_incr
SELECT COUNT(*) AS total_rows
FROM dbo.stg_orders_incr; -- 800 rows


--Number of orders from "staging- source table" that are not in "fact_orders - target table"
SELECT COUNT(*) AS new_orders
FROM dbo.stg_orders_incr AS si
WHERE NOT EXISTS (SELECT 1
				  FROM dbo.fact_orders AS f
				  WHERE si.order_id = f.order_id); -- 500 unmatched rows


--Number of existing orders whose status or total is changed
SELECT COUNT(*) AS update_existing_orders
FROM dbo.stg_orders_incr AS si
WHERE EXISTS (SELECT 1
			  FROM dbo.fact_orders AS f
			  WHERE si.order_id = f.order_id
			  AND (si.order_status <> f.order_status
				   OR si.order_total <> f.order_total)
			  ); --300 matched rows that need update

/*SELECT *
FROM dbo.stg_orders_incr AS si
WHERE EXISTS (SELECT 1
			  FROM dbo.fact_orders AS f
			  WHERE si.order_id = f.order_id
			  AND (si.order_status <> f.order_status
				   OR si.order_total <> f.order_total)
			  ); --300 matched rows that need update */
--Before merge
SELECT * FROM dbo.fact_orders WHERE order_id = 6017353;

BEGIN TRANSACTION;
--Upsert
MERGE INTO dbo.fact_orders AS tgt
USING dbo.stg_orders_incr AS src
ON tgt.order_id = src.order_id
WHEN MATCHED 
AND (src.order_status <> tgt.order_status
	OR src.order_total <> tgt.order_total)
THEN UPDATE SET 
	tgt.order_status = src.order_status,
	tgt.order_total = src.order_total
WHEN NOT MATCHED BY TARGET
THEN INSERT(order_id, 
			order_date, 
			customer_id, 
			sales_rep_id, 
			order_status, 
			order_total)
	 VALUES(src.order_id,
			src.order_date,
			src.customer_id,
			src.sales_rep_id,
			src.order_status,
			src.order_total);

--After merge
SELECT * FROM dbo.fact_orders WHERE order_id = 6017353;

COMMIT;

SELECT @@TRANCOUNT; 

--Idempotency tested