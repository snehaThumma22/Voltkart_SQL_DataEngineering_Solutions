USE Voltkart;
GO

--Exploring the tables needed for fetching the customer and order information
SELECT TOP 1* FROM dbo.dim_customer;
SELECT TOP 1* FROM dbo.fact_orders;


SELECT COUNT(customer_id) FROM dbo.dim_customer; --2000 customers
SELECT COUNT(DISTINCT customer_id) FROM dbo.fact_orders; --2000 customers

--Customer id's that do not exist in customer table
--Orphan customer id's from facts that are not in customer table - 0 rows returned
SELECT f.customer_id
FROM dbo.fact_orders AS f
WHERE NOT EXISTS
(SELECT 1
 FROM dbo.dim_customer AS c
 WHERE c.customer_id = f.customer_id);


--Solution: Customers who never placed the order - 0 
--Anti-join using NOT EXISTS (preferred)
SELECT c.customer_id,
	   c.customer_name,
	   c.signup_date
FROM dbo.dim_customer AS c
WHERE NOT EXISTS
(SELECT 1
 FROM dbo.fact_orders AS f
 WHERE c.customer_id = f.customer_id);

 --Anti-join using NULL
 SELECT c.customer_id,
	   c.customer_name,
	   c.signup_date
FROM dbo.dim_customer AS c
LEFT JOIN dbo.fact_orders AS f
ON c.customer_id = f.customer_id
WHERE f.customer_id IS NULL;