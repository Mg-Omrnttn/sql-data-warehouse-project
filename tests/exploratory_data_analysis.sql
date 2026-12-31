-- Exploratory Data Analysis, EDA
-----------------------------------------
-- Database Exploration
-----------------------------------------
-- Explore all objects in the Database
SELECT * FROM INFORMATION_SCHEMA.TABLES

-- Explore all columns in the Database
SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'dim_customers'

-----------------------------------------
-- Dimensions Exploration
-----------------------------------------
-- Explore all countries our customers come from.
SELECT DISTINCT country FROM [gold].[dim_customers]

-- Explore all categories, "The major divisions"
SELECT DISTINCT [category],[subcategory],[product_name]   FROM [gold].[dim_products]
ORDER BY 1, 2, 3

-----------------------------------------
-- Date Exploration
-----------------------------------------
-- Find the data of the first and last order
SELECT MIN(order_date),
MAX(order_date),
DATEDIFF(month, MIN(order_date), MAX(order_date)) AS order_range_years
FROM [gold].[fact_sales]

-- Find the youngest and ildest customer
SELECT 
MIN([birthdate]),
DATEDIFF(year, MIN([birthdate]), GETDATE()) AS oldest_age,
MAX([birthdate]),
DATEDIFF(year, MIN([birthdate]), MAX([birthdate])) AS customer_range_years
FROM [gold].[dim_customers]

-----------------------------------------
-- Measure Exploration
-----------------------------------------
-- Find the total sales
SELECT SUM([sales_amount]) AS total_sales FROM [gold].[fact_sales]

-- Find how many items are sold
SELECT SUM([quantity]) AS quantity FROM [gold].[fact_sales]

-- Find the average selling price
SELECT AVG([price]) AS avg_price FROM [gold].[fact_sales]

-- Find the total number of orders 
SELECT COUNT([order_number]) AS total_orders  FROM [gold].[fact_sales] 
SELECT COUNT(DISTINCT [order_number]) AS total_orders  FROM [gold].[fact_sales] 
SELECT * FROM [gold].[fact_sales] 
WHERE order_number = 'SO54496'

-- Find the total number of products
SELECT COUNT([product_key]) AS total_proucts FROM [gold].[dim_products]
---SELECT COUNT(DISTINCT [product_key]) AS total_proucts FROM [gold].[dim_products]

-- Find the total number of customers
SELECT COUNT(customer_key) AS total_customers FROM [gold].[dim_customers]
-- Find the total number of customers that have placed an order
SELECT COUNT(DISTINCT(customer_key)) AS total_customers FROM [gold].[fact_sales] 

-- Generate a Report that shows all key metrices of the business
SELECT 'Total sales' AS measure_name, SUM([sales_amount]) AS measure_vaue FROM [gold].[fact_sales] 
UNION ALL
SELECT 'Total quantity', SUM([quantity]) FROM [gold].[fact_sales] 
UNION ALL
SELECT 'Average price', AVG([price]) FROM [gold].[fact_sales]
UNION ALL
SELECT 'Total Nr. Orders', COUNT(DISTINCT [order_number]) FROM [gold].[fact_sales] 
UNION ALL
SELECT 'Total Nr. Products', COUNT([product_key]) FROM [gold].[dim_products]
UNION ALL
SELECT 'Total Nr. Customers', COUNT(customer_key) FROM [gold].[dim_customers]

-----------------------------------------
-- Magnitude Analysis
-- (Comparison of measure values by categories)
-----------------------------------------
-- Find total customers by countries
---SELECT * FROM [gold].[dim_customers]
SELECT country, COUNT(customer_key) AS total_customers
FROM [gold].[dim_customers]
GROUP BY country
ORDER BY total_customers DESC

-- Find total customers by gender
SELECT gender, COUNT(customer_key) AS total_customers
FROM [gold].[dim_customers]
GROUP BY gender
ORDER BY total_customers DESC

-- Find total products by category
SELECT category, COUNT(product_key) AS total_products
FROM [gold].[dim_products]
GROUP BY category
ORDER BY total_products DESC

-- What is the average costs in each category
SELECT category, AVG(cost) AS average_costs
FROM [gold].[dim_products]
GROUP BY category
ORDER BY average_costs DESC

-- What is the total revenue generated for each category ??? 
SELECT 
	p.category,
	SUM(f.sales_amount) AS total_revenue
FROM [gold].[fact_sales] f
LEFT JOIN [gold].[dim_products] p
ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY total_revenue DESC

-- Find total revenue genarated for each customer
SELECT 
	c.customer_key,
	c.first_name,
	c.last_name,
	SUM(f.sales_amount) AS total_revenue
FROM [gold].[fact_sales] f
LEFT JOIN [gold].[dim_customers] c
ON f.customer_key = c.customer_key
GROUP BY 
	c.customer_key,
	c.first_name,
	c.last_name
ORDER BY total_revenue DESC

-- What is the distribution of sold items across countries
SELECT 
	c.country,
	SUM(f.quantity) AS total_sold_items
FROM [gold].[fact_sales] f
LEFT JOIN [gold].[dim_customers] c
ON f.customer_key = c.customer_key
GROUP BY c.country
ORDER BY total_sold_items DESC

-----------------------------------------
-- Magnitude Analysis
-----------------------------------------
-- Which 5 products generate the highest revenue
SELECT TOP 5
	p.product_name,
	SUM(f.sales_amount) AS total_revenue
FROM [gold].[fact_sales] f
LEFT JOIN [gold].[dim_products] p
ON f.product_key = p.product_key
GROUP BY p.product_name
ORDER BY total_revenue DESC

-- What are the 5 owrst-performing products in terms of sales
SELECT TOP 5
	p.product_name,
	SUM(f.sales_amount) AS total_revenue
FROM [gold].[fact_sales] f
LEFT JOIN [gold].[dim_products] p
ON f.product_key = p.product_key
GROUP BY p.product_name
ORDER BY total_revenue

SELECT *
FROM (
	SELECT
		p.product_name,
		SUM(f.sales_amount) AS total_revenue,
		ROW_NUMBER() OVER (ORDER BY SUM(f.sales_amount) DESC) AS rank_products
	FROM [gold].[fact_sales] f 
	LEFT JOIN [gold].[dim_products] p
	ON f.product_key = p.product_key
	GROUP BY p.product_name
)t
WHERE rank_products <= 5

SELECT *
FROM (
	SELECT
		p.product_name,
		SUM(f.sales_amount) AS total_revenue,
		RANK() OVER (ORDER BY SUM(f.sales_amount) DESC) AS rank_products
	FROM [gold].[fact_sales] f 
	LEFT JOIN [gold].[dim_products] p
	ON f.product_key = p.product_key
	GROUP BY p.product_name
)t
WHERE rank_products <= 5

-- Find the top 10 customers who have generated the jighest revenue
SELECT TOP 10
	c.customer_key,
	c.first_name,
	c.last_name,
	SUM(f.sales_amount) AS total_revenue
FROM [gold].[fact_sales] f
LEFT JOIN [gold].[dim_customers] c
ON f.customer_key = c.customer_key
GROUP BY 
	c.customer_key,
	c.first_name,
	c.last_name
ORDER BY total_revenue DESC

-- The 3 customers with the fewest orders placed
SELECT TOP 3
	c.customer_key,
	c.first_name,
	c.last_name,
	COUNT(DISTINCT order_number) AS total_orders
FROM [gold].[fact_sales] f
LEFT JOIN [gold].[dim_customers] c
ON f.customer_key = c.customer_key
GROUP BY 
	c.customer_key,
	c.first_name,
	c.last_name
ORDER BY total_orders

