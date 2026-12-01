USE Voltkart;
GO

--Exploring the tables needed for fetching the order and order items information
SELECT TOP 1* FROM dbo.fact_orders;
SELECT TOP 1* FROM dbo.dim_customer;


/*GRAIN: per row per customer per completed order.
  CTE1: Get unique months per customer_id
  CTE2: Get previous month per customer_id
  CTE3: Create gap_streak, identifying break in the streak.
  CTE4: Get consecutive months per streak group for each customer.
  Main query: Get longest streak using streak groups per customer. */
WITH customer_months AS (
	SELECT  DISTINCT DATETRUNC(MONTH, order_date) AS order_month,
			customer_id
	FROM dbo.fact_orders 
	WHERE order_status = 'Completed'
	--ORDER BY customer_id, order_month
	),
	previous_value AS (
	SELECT order_month,
		   LAG(order_month) OVER (PARTITION BY customer_id ORDER BY order_month) AS previous_month,
		   customer_id
	FROM customer_months
	),
	streak_total AS (
	SELECT customer_id,
		   order_month,
		   DATEDIFF(MONTH, previous_month, order_month) AS months_difference,
		   CASE WHEN DATEDIFF(MONTH, previous_month, order_month) > 1 
					OR DATEDIFF(MONTH, previous_month, order_month) IS NULL 
					THEN 1 -- new streak
				ELSE 0 -- existing streak
			END AS gap_streak
	FROM previous_value
	),
	streak_groups AS (
	SELECT s.customer_id,
		   s.order_month,
		   s.months_difference,
		   s.gap_streak,
		   SUM(gap_streak) OVER (
							PARTITION BY s.customer_id 
							ORDER BY s.order_month
							ROWS BETWEEN UNBOUNDED PRECEDING 
							AND CURRENT ROW) AS streak_group_id
	FROM streak_total AS s
	),
	consecutive_month AS (
	SELECT customer_id,
		   COUNT(*) AS consecutive_months
	FROM streak_groups
	GROUP BY streak_group_id,
			 customer_id
    --ORDER BY customer_id, streak_group_id
	)
SELECT cm.customer_id,
		c.customer_name,
		ISNULL(MAX(cm.consecutive_months), 0) AS longest_streak
FROM dbo.dim_customer AS c
LEFT JOIN consecutive_month AS cm
ON cm.customer_id = c.customer_id
GROUP BY cm.customer_id, c.customer_name
ORDER BY cm.customer_id
	
					
	 


	 