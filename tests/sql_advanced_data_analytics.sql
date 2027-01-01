-- SQL Advanced Data Analytics Project
-----------------------------------------
-- Change Pver Time Analysis
-----------------------------------------
-- Total sales over time
SELECT
	YEAR(order_date) AS order_year,
	MONTH(order_date) AS order_month,
	SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY YEAR(order_date), MONTH(order_date)

SELECT
	DATETRUNC(month, order_date) as order_date,
	SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(month, order_date)
ORDER BY DATETRUNC(month, order_date)

SELECT
	FORMAT(order_date, 'yyyy-MMMM') as order_date,
	SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY FORMAT(order_date, 'yyyy-MMMM')
ORDER BY FORMAT(order_date, 'yyyy-MMMM')

-----------------------------------------
-- Cumulative Analysis
-----------------------------------------
-- Calculate the total sales per month and 
-- the running total of sales over time.
SELECT
	order_date,
	total_sales, 
	--SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales
	SUM(total_sales) OVER (PARTITION BY YEAR(order_date) ORDER BY order_date) AS running_total_sales -- when accumulation in each year is required.
FROM (
	SELECT 
		DATETRUNC(month, order_date) AS order_date,
		SUM(sales_amount) AS total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(month, order_date)
)t 

SELECT
	order_date,
	total_sales, 
	SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales, 
	SUM(avg_price) OVER (ORDER BY order_date) AS moving_average_price
FROM (
	SELECT 
		DATETRUNC(year, order_date) AS order_date,
		SUM(sales_amount) AS total_sales,
		AVG(price) AS avg_price
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(year, order_date)
)t 

-----------------------------------------
-- Performance Analysis
-----------------------------------------
/*
Analyze the yearly performance of products by comparing their sales
to both average sales and performance of the product and previous year's sales
*/
WITH cte_yearly_product_sales AS ( -- Common Table Expression
SELECT
	YEAR(f.order_date) AS order_year,
	p.product_name,
	SUM(f.sales_amount) AS current_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY 
	YEAR(f.order_date),
	p.product_name
)
SELECT
	order_year,
	product_name,
	current_sales,
	AVG(current_sales) OVER (PARTITION BY product_name) AS average_sales,
	current_sales - (AVG(current_sales) OVER (PARTITION BY product_name)) AS diff_Avg,
	CASE WHEN current_sales - (AVG(current_sales) OVER (PARTITION BY product_name)) > 0 THEN 'Above avg'
		WHEN current_sales - (AVG(current_sales) OVER (PARTITION BY product_name)) < 0 THEN 'Below avg'
		ELSE 'Avg'
	END AS 'Flag_avg',
	-- year-over-year Analysis
	LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS prv_sales,
	current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS diff_Prv,
	CASE WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'
		WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease'
		ELSE 'No change'
	END AS 'Flag_prv'
FROM cte_yearly_product_sales
ORDER BY 
	product_name,
	order_year

-----------------------------------------
-- Part to Whole Analysis
-- (Proportional analysis, percentage)
-----------------------------------------
-- Which categories contribute the most to overall sales?
WITH cte_category_sales AS (
SELECT
	category,
	SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
GROUP BY category
)
SELECT
	category,
	total_sales,
	SUM(total_sales) OVER () overall_sales,
	CONCAT( ROUND( (CAST (total_sales AS FLOAT) / SUM(total_sales) OVER ()) * 100 , 2) , '%') AS percentage_of_total
FROM cte_category_sales
ORDER BY total_sales DESC

-----------------------------------------
-- Data Segmentation
-----------------------------------------
/*
Segment products into cost ranges and
count how many products fall into each segment
*/
WITH cte_product_segment AS (
	SELECT
		product_key,
		product_name,
		cost,
		CASE WHEN cost < 100 THEN 'Below 100'
			WHEN cost BETWEEN 100 AND 500 THEN '100-500'
			WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
			ELSE 'Above 1000'
		END AS 'cost_range'
	FROM gold.dim_products p
)
SELECT
	cost_range,
	COUNT(product_key) AS total_products
FROM cte_product_segment
GROUP BY cost_range
ORDER BY total_products DESC

/*
Group customers into three segments based on their spending behaviour:
	VIP: Customers with at least 12 months of history and spending more that €5,000.
	Regular: Customers with at least 12 months of history but spending €5,000 or less.
	New: Customer with a lifespan lesse than 12 months.
And find the total number of customers by each group
*/
WITH cte_customer_spending AS (
	SELECT 
		c.customer_key,
		SUM(f.sales_amount) AS total_spending,
		MIN(f.order_date) AS first_order,
		MAX(f.order_date) AS last_order,
		DATEDIFF( month, MIN(f.order_date), MAX(f.order_date)) AS lifespan
	FROM [gold].[fact_sales] f
	LEFT JOIN [gold].[dim_customers] c
	ON f.customer_key = c.customer_key
	GROUP BY c.customer_key
)
SELECT 
	customer_segment,
	COUNT(customer_key) AS total_customers
FROM ( --subquery
	SELECT
		customer_key,
		total_spending,
		lifespan,
		CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
			WHEN lifespan >= 12 AND total_spending <= 5000 THEN 'Regular'
			ELSE 'New'
		END customer_segment
	FROM cte_customer_spending
)t 
GROUP BY customer_segment
ORDER BY total_customers
