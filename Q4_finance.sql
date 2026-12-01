USE Voltkart;
GO

--Exploring the tables needed for fetching the order information
SELECT TOP 1* FROM dbo.fact_orders;
SELECT DISTINCT order_status FROM dbo.fact_orders;

/*-- Get Monthly revenue
SELECT SUM(order_total) AS monthly_revenue,
	   DATETRUNC(MONTH, order_date) AS month_date
FROM dbo.fact_orders
WHERE order_status = 'Completed'
GROUP BY DATETRUNC(MONTH, order_date)
ORDER BY DATETRUNC(MONTH, order_date); -- 27 rows

SELECT DISTINCT DATETRUNC(MONTH, order_date)
FROM dbo.fact_orders
WHERE order_status = 'Completed'; -- 27 rows

SELECT YEAR(order_date),
	   COUNT(DISTINCT MONTH(order_date))
FROM dbo.fact_orders
WHERE order_status = 'Completed'
GROUP BY YEAR(order_date); -- Total 27 rows

SELECT YEAR(order_date),
	   COUNT(DISTINCT MONTH(order_date))
FROM dbo.fact_orders
WHERE order_status = 'Completed' AND MONTH(order_date) = 12
GROUP BY YEAR(order_date); */

/*
  Grain: Month level.
  First CTE gives monthly revenue.
  Main query calculates running total and mom_percentage_change.*/
WITH monthly_revenue_data AS (
	SELECT DATETRUNC(MONTH, order_date) AS order_month,
		   SUM(order_total) AS monthly_revenue
	FROM dbo.fact_orders
	WHERE order_status = 'Completed'
	GROUP BY DATETRUNC(MONTH, order_date)
	),
	previous_value_data AS (
	SELECT order_month,
		   monthly_revenue,
		   SUM(monthly_revenue) OVER (ORDER BY order_month RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
		   LAG(monthly_revenue, 1) OVER (ORDER BY order_month)  AS previous_value
	FROM monthly_revenue_data
	)
	SELECT FORMAT(order_month, 'yyyy-MM') AS order_month,
		   order_month,
		   monthly_revenue,
		   running_total,
		   (monthly_revenue - previous_value)*100.0/NULLIF(previous_value, 0) AS mom_pct_change
	FROM previous_value_data; --27 rows are returned.
	
--Validating sum of monthly revenue is equal to total revenue.
--SELECT SUM(order_total) AS total_revenue FROM dbo.fact_orders WHERE order_status = 'Completed';

-- last month running total should be equal to total completed monthly revenue.
/*SELECT TOP 1 YEAR(order_month),
			 MONTH(order_month),
		     running_total
FROM final_validation
ORDER BY running_total DESC; -- 1779275752.7500000000

SELECT SUM(monthly_revenue)
	FROM final_validation; --1779275752.7500000000 
	
--No calendar months are missing
SELECT COUNT(*) AS actual_month_count,
	DATEDIFF(MONTH, MIN(order_month), MAX(order_month)) + 1 AS expected_month
FROM final_validation;*/