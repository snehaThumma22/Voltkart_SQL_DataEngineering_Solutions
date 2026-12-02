### Voltkart - Electronics & Appliance Retailer 

## PROJECT OVERVIEW:
- This project demonstrates the application of advanced SQL concepts to solve real-world business and data engineering problems for Voltkart, a retail business.
- The project covers business analytics, hierarchical data processing, incremental data loading, Change Data Capture (CDC), query performance optimization and customer retention analysis using Microsoft SQL Server.
- The primary objective is to develop efficient, accurate and maintainable SQL solutions while validating data correctness and measuring query performance.

## Technologies Used
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- T-SQL
- Github

## Dataset Overview
- The Voltkart database contains retail transaction data, customer information, product details, employment hierarchy and incremental data feeds.

### Tables AND Description
- `fact_orders` - Order level transaction data
- `fact_order_items` - Product level order data
- `dim_customer` - Customer information
- `dim_employee` - Employee information and reporting hierarchy
- `dim_product` - Product details, pricing and cost
- `dim_category` - Hierarchical product categories
- `stg_orders_incr` - Incremental batch with updated and new orders
- `cdc_product_changes` - Product changes with insert, update and delete operation codes

## Business problems & Solutions
- Q1 Top 20 completed orders by value.
- Q2 Customers who never placed an order: Inorder to re-engage people who registered. Marketing requirement.
- Q3 Top 3 revenue generating products per category.
- Q4 Monthly revenue, Running total and month over month revenue percentage: Finance requirement.
- Q5 Customer segmentation by life time spend: CRM team requirement.
- Q6 Hierarchical product category: Catalogue team requirement.
- Q7 Employment team revenue across the reporting hierarchy. Performance rolled up chart of the oragnisation.
- Q8 Incremental order loading. Loading the updates and adding new orders.
- Q9 Product change data capture. Sync between target and source systems using operation modes in cdc log.
- Q10 Query performance optimization. SARGability, execution plans, Indexes.
- Q11 Longest consecutive months of a customer's purchasing streak.

### Note: Q8, Q9, Q10
## Q8 - Incremental Data Loading
- Implemented an incremental load using the MERGE statement to insert new orders and update existing order when their status or total changed.
### Metric & Result
- Initial order count       - 30,000
- Inserted records          - 500
- Updated records           - 300
- Final order count         - 30,500
- Records affected after re-execution - 0

- Idempotency was verified by re-executing the MERGE statement with out generating the duplicate records or unnecessary updates.

## Q9 - Change Data Capture
- Implement operation based CDC processing using a single MERGE statement.
### Metric & Result
- Initial product count     - 400
- Inserted products         - 10
- Updated products          - 20
- Deleted products          - 5
- Final product count       - 405

- Physical deletion of 5 products resulted in historical order-item records losing their corresponding product dimension records. 
- Implemented physical delete as required by the assignment
- In production, soft deletion should be considered to preserve historical referential integrity.

## Q10 - Query Optimization
### The original query was optimized through:
1. Replacing non-SARGable filter `YEAR()` with date range.
2. Reconstructing the query using CTEs and aggregations.
3. Creating targeted nonclustered indexes.
4. Comparing actual execution plans.
5. Measuring performance using `SET STATISTICS IO` & `SET STATISTICS TIME`

### Performance Metrics

| Metrics | Before | After |
|---|---:|---:|
| `fact_orders` logical reads | 506 | 298 |
| `fact_order_items` logical reads | 415 | 220 |
| **Total logical reads** | **921** | **518** |
| CPU time | 141 ms | 125 ms |
| Elapsed time | 648 ms | 195 ms |
| Result row count | 1,965 | 1,965 |


- Logical read reduction: 43.76%
- Observed elapsed time reduction: 69.91%
- The optimised execution plan `INDEX SEEK` on date range filter and `INDEX SCAN` on covering the order items index.
- Results are validated using `EXCEPT`


## DATA VALIDATION:
- The following data validation techniques have been applied through out the project.
1. Source and target record count comparisons.
2. Duplicate record checks.
3. Missing record identification using `NOT EXISTS`.
4. Hierarchial completeness and depth validation.
5. Incremental load idempotency verification.
6. CDC operation count.
7. Query result validation checks.


## PRODUCTION CONSIDERATION:
- The following enchanments can be considered for production implementation.
1. Watermark management for incremental extraction.
2. Updating watermarks after succesful load validation.
3. Soft deletion to preserve historical integrity.


