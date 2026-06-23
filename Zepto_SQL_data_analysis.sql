-- ==============================================================================
-- 🛒 ZEPTO E-COMMERCE SQL DATA ANALYSIS
-- ==============================================================================
-- Description: This script performs Data Exploration, Cleaning, and Analysis 
--              on the Zepto e-commerce product inventory database.
-- ==============================================================================

-- ==============================================================================
-- 🔍 PART 1: DATA EXPLORATION
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1.1 Total Number of Rows
-- ------------------------------------------------------------------------------
-- Objective: Find the total number of products in the database to understand the dataset size.
SELECT COUNT(*) AS total_products 
FROM zepto;


-- ------------------------------------------------------------------------------
-- 1.2 Quick Data Preview
-- ------------------------------------------------------------------------------
-- Objective: View the first 10 rows to understand the structure, columns, and sample values.
SELECT * 
FROM zepto 
LIMIT 10;


-- ------------------------------------------------------------------------------
-- 1.3 Find Unique Categories
-- ------------------------------------------------------------------------------
-- Objective: Extract a list of all unique product categories available, sorted alphabetically.
SELECT DISTINCT category 
FROM zepto 
ORDER BY category ASC;


-- ------------------------------------------------------------------------------
-- 1.4 Stock Availability Check
-- ------------------------------------------------------------------------------
-- Objective: Compare the count of in-stock vs. out-of-stock products.
SELECT 
    outOfStock, 
    COUNT(sku_id) AS product_count 
FROM zepto 
GROUP BY outOfStock;


-- ------------------------------------------------------------------------------
-- 1.5 Products with Multiple SKUs
-- ------------------------------------------------------------------------------
-- Objective: Identify product names with multiple SKUs (variants or potential duplicates) in descending order.
SELECT 
    name, 
    COUNT(sku_id) AS sku_count
FROM zepto
GROUP BY name
HAVING COUNT(sku_id) > 1
ORDER BY sku_count DESC;


-- ------------------------------------------------------------------------------
-- 1.6 Integrity Check: Scan for NULL Values
-- ------------------------------------------------------------------------------
-- Objective: Check for NULL values in key columns to evaluate data quality and integrity.
SELECT * 
FROM zepto
WHERE name IS NULL
   OR category IS NULL
   OR mrp IS NULL
   OR discountPercent IS NULL
   OR discountedSellingPrice IS NULL
   OR weightInGms IS NULL
   OR availableQuantity IS NULL
   OR outOfStock IS NULL
   OR quantity IS NULL;


-- ==============================================================================
-- 🧹 PART 2: DATA CLEANING
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 2.1 Identify Pricing Anomalies
-- ------------------------------------------------------------------------------
-- Objective: Find products with a base price (MRP) or discounted price of zero to catch database errors.
SELECT * 
FROM zepto 
WHERE mrp = 0 
   OR discountedSellingPrice = 0;


-- ------------------------------------------------------------------------------
-- 2.2 Delete Invalid Pricing Records
-- ------------------------------------------------------------------------------
-- Objective: Clean the database by deleting products with a zero base price (MRP), as they are invalid.
DELETE FROM zepto 
WHERE mrp = 0.0;


-- ------------------------------------------------------------------------------
-- 2.3 Convert Prices: Paise to Rupees
-- ------------------------------------------------------------------------------
-- Objective: Convert prices from paise (smaller unit) to rupees (main unit) for correct calculations.
UPDATE zepto
SET mrp = mrp / 100.0,
    discountedSellingPrice = discountedSellingPrice / 100.0;


-- ------------------------------------------------------------------------------
-- 2.4 Verify Updated Prices
-- ------------------------------------------------------------------------------
-- Objective: Verify the prices after the division update to ensure calculation correctness.
SELECT 
    mrp, 
    discountedSellingPrice 
FROM zepto
LIMIT 10;


-- ==============================================================================
-- 📊 PART 3: DATA ANALYSIS
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- Q1: Top 10 Best-Value Products
-- ------------------------------------------------------------------------------
-- Objective: Extract the top 10 products with the highest discount percentage.
SELECT DISTINCT 
    name, 
    mrp, 
    discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;


-- ------------------------------------------------------------------------------
-- Q2: High-Value Out-of-Stock Products
-- ------------------------------------------------------------------------------
-- Objective: Identify products priced above 300 that are currently out of stock to evaluate restocking priority.
SELECT DISTINCT 
    name, 
    mrp
FROM zepto
WHERE outOfStock = TRUE 
  AND mrp > 300
ORDER BY mrp DESC;


-- ------------------------------------------------------------------------------
-- Q3: Estimated Revenue per Category
-- ------------------------------------------------------------------------------
-- Objective: Calculate the total potential revenue for each category (price * available stock), sorted highest first.
SELECT 
    category,
    SUM(discountedSellingPrice * availableQuantity) AS total_revenue
FROM zepto
GROUP BY category
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------------------------
-- Q4: Premium Products with Low Discounts
-- ------------------------------------------------------------------------------
-- Objective: Find premium products (MRP > 500) that offer a discount of less than 10%.
SELECT DISTINCT 
    name, 
    mrp, 
    discountPercent
FROM zepto
WHERE mrp > 500 
  AND discountPercent < 10
ORDER BY mrp DESC, discountPercent DESC;


-- ------------------------------------------------------------------------------
-- Q5: Top 5 Highest-Discount Categories
-- ------------------------------------------------------------------------------
-- Objective: Identify the top 5 categories offering the highest average discount percentage.
SELECT 
    category,
    ROUND(AVG(discountPercent), 2) AS avg_discount
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC
LIMIT 5;


-- ------------------------------------------------------------------------------
-- Q6: Price per Gram for Large Products
-- ------------------------------------------------------------------------------
-- Objective: Calculate the price per gram for products over 100g to find the most cost-effective items.
SELECT DISTINCT 
    name, 
    weightInGms, 
    discountedSellingPrice,
    ROUND(discountedSellingPrice / weightInGms, 4) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram ASC;


-- ------------------------------------------------------------------------------
-- Q7: Weight Segment Categorization
-- ------------------------------------------------------------------------------
-- Objective: Group products into Low (<1kg), Medium (1kg-5kg), and Bulk (>=5kg) based on weight for shipping/logistics.
SELECT DISTINCT 
    name, 
    weightInGms,
    CASE 
        WHEN weightInGms < 1000 THEN 'Low'
        WHEN weightInGms < 5000 THEN 'Medium'
        ELSE 'Bulk'
    END AS weight_category
FROM zepto;


-- ------------------------------------------------------------------------------
-- Q8: Total Stock Weight per Category
-- ------------------------------------------------------------------------------
-- Objective: Calculate the total inventory weight per category (weight * available quantity) for warehouse space planning.
SELECT 
    category,
    SUM(weightInGms * availableQuantity) AS total_weight
FROM zepto
GROUP BY category
ORDER BY total_weight DESC;