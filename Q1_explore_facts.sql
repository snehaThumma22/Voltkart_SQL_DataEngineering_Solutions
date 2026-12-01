CREATE DATABASE Voltkart;
GO

USE Voltkart;
GO

--Exploring the tables needed for fetching the customer, employee and order information
SELECT TOP 1* FROM dbo.dim_customer;
SELECT TOP 1* FROM dbo.dim_employee;
SELECT TOP 1* FROM dbo.fact_orders;
SELECT TOP 1* FROM dbo.fact_order_items;
SELECT DISTINCT order_status FROM dbo.fact_orders;


--Retrieving highest 20 order totals
SELECT TOP(20) f.order_id, 
	   f.order_date,
	   c.customer_name,
	   e.employee_name AS sales_rep_name,
	   f.order_total
FROM dbo.fact_orders AS f
LEFT JOIN dbo.dim_customer AS c
ON f.customer_id = c.customer_id
LEFT JOIN dbo.dim_employee AS e
ON f.sales_rep_id = e.employee_id
WHERE f.order_status = 'Completed'
ORDER BY f.order_total DESC;