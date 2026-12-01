USE Voltkart;
GO

--Exploring the tables needed for fetching the customer and order information
SELECT TOP 1* FROM dbo.dim_customer;
SELECT TOP 1* FROM dbo.fact_orders;

--Verify Customer count
SELECT COUNT(*) AS total_rows,
	   COUNT(DISTINCT customer_id) AS customers_no_nulls,
	   COUNT(*) - COUNT(customer_id) AS nulls
FROM dbo.dim_customer; -- unique customer count = 2000

/* Grain: Customer level grain.
   Getting lifetime_spend of each customer: lifetime_spend_data CTE
   Creating quartiles over life time spend: quartile_data
   Get average life time spend per quartile: Main query */
WITH lifetime_spend_data AS (
	SELECT c.customer_id,
		   COALESCE(SUM(f.order_total), 0) AS lifetime_spend
	FROM dbo.dim_customer AS c
	LEFT JOIN dbo.fact_orders AS f
	ON c.customer_id = f.customer_id 
	AND f.order_status = 'Completed'
	GROUP BY c.customer_id
	--ORDER BY lifetime_spend DESC;
	),
	quartile_data AS (
	SELECT customer_id,
		   lifetime_spend,
		   NTILE(4) OVER (ORDER BY lifetime_spend DESC) AS quartile
	FROM lifetime_spend_data
	)
SELECT  quartile AS spend_quartile,
		COUNT(customer_id) AS customer_count,
		AVG(lifetime_spend) AS avg_lifetime_spend
FROM quartile_data
GROUP BY quartile
ORDER BY quartile;

/*VALIDATIONS
--Verify total lifetime_spend = total order_total
--Number of quartiles --Verified
WITH customer_grain AS (
	SELECT c.customer_id,
		   COALESCE(SUM(f.order_total), 0) AS lifetime_spend
	FROM dbo.dim_customer AS c
	LEFT JOIN dbo.fact_orders AS f
	ON c.customer_id = f.customer_id 
	AND f.order_status = 'Completed'
	GROUP BY c.customer_id -- 2000 rows
	)
	SELECT 
	SUM(lifetime_spend) AS total_lifetime_spend
	FROM customer_grain; --1779275752.7500000000
	/*
	SELECT COUNT(*)-COUNT(lifetime_spend) AS nulls_lifetime_spend
	FROM customer_grain -- 0 nulls in life time spend
	*/

SELECT SUM(order_total) AS total_completed_order
FROM dbo.fact_orders
WHERE order_status='Completed'; --1779275752.7500000000

--Verify every lower boundary is greater than the previous upper boundary 
WITH lifetime_spend_date AS (
	SELECT c.customer_id,
		   COALESCE(SUM(f.order_total), 0) AS lifetime_spend
	FROM dbo.dim_customer AS c
	LEFT JOIN dbo.fact_orders AS f
	ON c.customer_id = f.customer_id 
	AND f.order_status = 'Completed'
	GROUP BY c.customer_id
	--ORDER BY lifetime_spend DESC;
	),
	quartile_data AS (
	SELECT customer_id,
		   lifetime_spend,
		   NTILE(4) OVER (ORDER BY lifetime_spend DESC) AS quartile
	FROM lifetime_spend_date
	),
	range_data AS (
	SELECT quartile,
		   MIN(lifetime_spend) AS lower_boundary,
		   MAX(lifetime_spend) AS upper_boundary,
		   LEAD(MAX(lifetime_spend),1) OVER(ORDER BY MAX(lifetime_spend) DESC) AS upper_value
	FROM quartile_data
	GROUP BY quartile
	)
	SELECT 1
	FROM range_data
	WHERE upper_value < lower_boundary AND upper_value IS NOT NULL ;*/


