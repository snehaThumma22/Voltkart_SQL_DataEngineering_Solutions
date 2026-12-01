USE Voltkart;
GO

--Exploring the tables needed for fetching the employee and order information
SELECT TOP 1* FROM dbo.dim_employee;
SELECT TOP 1* FROM dbo.fact_orders;

SELECT COUNT(*) AS total_rows,
	   COUNT(DISTINCT e.employee_id) AS unique_employees,
	   COUNT(*) - COUNT(e.employee_id) AS null_value
FROM dbo.dim_employee AS e
LEFT JOIN dbo.fact_orders AS o
ON e.employee_id = o.sales_rep_id AND o.order_status = 'Completed'; -- 58 unique employee rows with completed orders.


/* GRAIN - One employee per row.
   Anchor/ starting record - every employee.
   Recursive - to add team member to all the teams they belong to.
   Main query - to get the total order revenue by team */
WITH employee_hierarchy AS (
	--anchor member
	SELECT employee_id AS root_employee_id,
		   employee_id
	FROM dbo.dim_employee
	
	UNION ALL

	--recursive member
	SELECT  eh.root_employee_id,
			e.employee_id
	FROM employee_hierarchy AS eh
	JOIN dbo.dim_employee AS e
	ON eh.employee_id = e.manager_id
	)
	SELECT  eh.root_employee_id,
			e.employee_name,
			e.role,
			COALESCE(SUM(f.order_total), 0) AS team_total_revenue
	FROM employee_hierarchy AS eh
	LEFT JOIN dbo.fact_orders AS f
	ON eh.employee_id = f.sales_rep_id 
	AND f.order_status = 'Completed'
	LEFT JOIN dbo.dim_employee AS e
	ON eh.root_employee_id = e.employee_id
	GROUP BY eh.root_employee_id,
			 e.employee_name,
			 e.role
	ORDER BY eh.root_employee_id; --58 rows

/* VALIDATION 
--Checking individual order revenues and comparing with above result
SELECT  f.sales_rep_id,
		COALESCE(SUM(f.order_total),0) AS sales_rep_total
FROM dbo.dim_employee AS e 
LEFT JOIN dbo.fact_orders AS f
ON f.sales_rep_id = e.employee_id AND f.order_status = 'Completed'
WHERE e.role = 'Sales Rep'
GROUP BY e.employee_id;


SELECT * FROM dbo.dim_employee 
WHERE manager_id IS NULL;

SELECT SUM(order_total) AS total_revenue
FROM dbo.fact_orders WHERE order_status = 'Completed'; */
