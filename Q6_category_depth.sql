USE Voltkart;
GO

--Exploring the table needed for fetching the category.
SELECT TOP 1* FROM dbo.dim_category; 
/*
SELECT category_id,
	   category_name,
	   0 AS depth_level,
	   category_name AS category_path
FROM dbo.dim_category
WHERE category_name = 'Computers';*/


WITH category_hierarchy AS (
	-- anchor member
	SELECT category_id,
		   category_name,
		   0 AS depth_level,
		   CAST(category_name AS VARCHAR(MAX)) AS category_path
	FROM dbo.dim_category
	WHERE category_name = 'Computers'

	UNION ALL

	--recursive member
	SELECT c.category_id,
		   c.category_name,
		   ch.depth_level + 1 AS depth_level,
		   CAST(CONCAT(ch.category_path, '->', c.category_name) AS VARCHAR(MAX)) AS category_path
	FROM dbo.dim_category as c
	JOIN category_hierarchy as ch
	ON ch.category_id = c.parent_category_id
	)
	SELECT * FROM category_hierarchy
	OPTION (MAXRECURSION 100);

/* VALIDATION QUERIES
SELECT *
FROM dbo.dim_category AS c
INNER JOIN category_hierarchy as ch
ON c.parent_category_id = ch.category_id
WHERE NOT EXISTS (
SELECT *
FROM category_hierarchy AS ch2
WHERE ch2.category_id = c.category_id)
	
SELECT ch.depth_level AS parent_depth_level,
		ch.category_id,
		ch2.depth_level AS child_depth_level
FROM category_hierarchy AS ch
JOIN dbo.dim_category AS c
ON ch.category_id = c.parent_category_id
JOIN category_hierarchy AS ch2
ON ch2.category_id = c.category_id
WHERE ch2.category_path <> CONCAT(ch.category_path, '->', c.category_name);

SELECT COUNT(DISTINCT category_id),
	COUNT(category_id),
	COUNT(*)
FROM category_hierarchy; --8,8,8
*/





	


	


	


