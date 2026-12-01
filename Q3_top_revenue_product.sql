USE Voltkart;
GO

--Exploring the tables needed for fetching the category, product, 
-- order_items and order information
SELECT TOP 1* FROM dbo.dim_product;
SELECT TOP 1* FROM dbo.dim_category;
SELECT TOP 1* FROM dbo.fact_orders;
SELECT TOP 1* FROM dbo.fact_order_items;
SELECT DISTINCT order_status FROM dbo.fact_orders;


SELECT COUNT(c.category_id)
FROM dbo.dim_category AS c
LEFT JOIN dbo.dim_product AS p
ON c.category_id = p.category_id
GROUP BY c.category_id;


/*
GRAIN: Product per row.
First CTE returns total revenue per product.
Each row is a product.
Second CTE ranks the total revenue per product in
each category using DENSE_RANK().
The main query filters out for TOP 3 highest revenue products per category.
*/
WITH total_revenue_product AS (
	SELECT foi.product_id,
			SUM(foi.line_amount) AS total_revenue
	FROM dbo.fact_order_items AS foi
	LEFT JOIN dbo.fact_orders AS f
	ON foi.order_id = f.order_id
	WHERE f.order_status = 'Completed'
	GROUP BY foi.product_id
	),
	revenue_rank_category AS (
	SELECT c.category_name,
		   p.product_name,
		   t.total_revenue,
		   DENSE_RANK() OVER (PARTITION BY p.category_id ORDER BY t.total_revenue DESC) AS revenue_rank
	FROM total_revenue_product AS t
	LEFT JOIN dbo.dim_product AS p
	ON t.product_id = p.product_id
	LEFT JOIN dbo.dim_category AS c 
	ON p.category_id = c.category_id
	)
	SELECT *
	FROM revenue_rank_category
	WHERE revenue_rank < 4 
	ORDER BY category_name, revenue_rank
	
/*
	SELECT category_name,
		   COUNT(*)
	FROM final_validation
	GROUP BY category_name
	HAVING COUNT(*) >3;*/


/*Validations
--Returns one row per product_id
SELECT COUNT(DISTINCT product_id) AS product_count_orders
FROM dbo.fact_order_items; -- 400 unique products
SELECT COUNT(product_id) AS product_count
FROM dbo.dim_product; -- 400 unique products

SELECT COUNT(DISTINCT product_id) AS product_count_orders
FROM dbo.fact_order_items AS foi
LEFT JOIN dbo.fact_orders AS f
ON foi.order_id = f.order_id
WHERE f.order_status = 'Completed';


--First CTE should return 400 rows.
SELECT foi.product_id,
		SUM(foi.line_amount) AS total_revenue
FROM dbo.fact_order_items AS foi
LEFT JOIN dbo.fact_orders AS f
ON foi.order_id = f.order_id
WHERE f.order_status = 'Completed'
GROUP BY foi.product_id;

--Checked no nulls in product_name, category_name in CTE
--Checked if the ranking is correct */
