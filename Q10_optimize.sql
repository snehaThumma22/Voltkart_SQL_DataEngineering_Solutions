USE Voltkart;
GO

--Exploring the tables needed for fetching the order and order items information
SELECT TOP 1* FROM dbo.fact_order_items;
SELECT TOP 1* FROM dbo.fact_orders;

--Old query
SELECT o.customer_id, COUNT(*) AS orders_2024,
        (SELECT SUM(oi.line_amount)
            FROM fact_order_items oi
            JOIN fact_orders o2 ON o2.order_id = oi.order_id
            WHERE o2.customer_id = o.customer_id) AS lifetime_value
FROM fact_orders o
WHERE o.order_date >= '2024-01-01' AND o.order_date < '2025-01-01'
GROUP BY o.customer_id;

SET STATISTICS IO ON; -- logical reads, physical reads and scans
SET STATISTICS TIME ON; -- CPU, Elasped time

--Improved readability
WITH orders_2024 AS (
    SELECT customer_id,
           COUNT(*) AS total_orders
    FROM dbo.fact_orders AS f
    WHERE f.order_date >= '2024-01-01' AND f.order_date < '2025-01-01'
    GROUP BY f.customer_id
    ),
    order_spend AS (
    SELECT  customer_id,
            SUM(foi.line_amount) AS lifetime_spend
    FROM dbo.fact_order_items AS foi
    JOIN dbo.fact_orders AS f
    ON foi.order_id = f.order_id
    GROUP BY f.customer_id
    )
    SELECT o_2.customer_id,
            o_2.total_orders,
            o_1.lifetime_spend
    FROM orders_2024 AS o_2
    LEFT JOIN order_spend AS o_1
    ON o_1.customer_id = o_2.customer_id;

--Check any indexes present on these tables.
EXEC sp_helpindex 'dbo.fact_orders';

EXEC sp_helpindex 'dbo.fact_order_items';

--Created Indexes for tables.
CREATE NONCLUSTERED INDEX IX_FactOrders_OrderDate
ON dbo.fact_orders (order_date)
INCLUDE (customer_id);

CREATE NONCLUSTERED INDEX IX_FactOrderItems_OrderId
ON dbo.fact_order_items (order_id)
INCLUDE (line_amount);
       
--Rewrote DATE filtering to make the performance better
--also to use DATE column for indexing.

--Made the code readable using CTEs.

--Created indexes for fact_orders & fact_order_items.

--Total improvement: 
--Logical reads reduction by 44%
--Elapsed time reduction by 70%
--Detailed out in README.md


