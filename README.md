# 🛒 Zepto E-Commerce SQL Data Analysis Project

This project focuses on **exploring, cleaning, and analyzing** the product inventory of Zepto, a rapid e-commerce delivery platform. By writing structured SQL queries, we transform raw inventory metrics into actionable business intelligence—evaluating stock risks, estimating category revenues, optimizing pricing models, and preparing warehouse logistics.

---

## 🛠️ Tools & Technologies Used
* **SQL (Structured Query Language):** Used as the core analytical engine to explore database size, perform data cleaning (deleting erroneous rows and converting paise to rupees), and execute multi-dimensional data analysis.
* **Markdown:** Used to build this premium, developer-friendly project documentation with clean formatting, tables, and structured query walkthroughs.

---

## 📊 Dataset Schema & Overview
The analysis is based on the dataset `zepto_v2 (1).csv` which contains **3,732 product rows** and 9 primary columns:

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `Category` | VARCHAR | The broad product department (e.g., Cooking Essentials, Fruits & Vegetables) |
| `name` | VARCHAR | The descriptive name of the product |
| `mrp` | INT / DOUBLE | Maximum Retail Price (originally in paise, converted to rupees) |
| `discountPercent` | INT | The discount percentage offered on the product |
| `discountedSellingPrice` | INT / DOUBLE | The actual sale price after discount (converted to rupees) |
| `weightInGms` | INT | The weight of the product in grams |
| `availableQuantity` | INT | The quantity of units currently in stock |
| `outOfStock` | BOOLEAN | Stock status flag (`TRUE` = out of stock, `FALSE` = in stock) |
| `quantity` | INT | The pack size or item quantity per unit |

---

## 🛠️ Step-by-Step SQL Documentation

### 🔍 PART 1: DATA EXPLORATION

#### 1.1 Total Number of Rows
* **Goal / Business Objective:** Determine the exact size of the product database to understand the dataset scope.
* **How It Was Solved:** We used `COUNT(*)` which aggregates all rows in the table.
* **SQL Query:**
  ```sql
  SELECT COUNT(*) AS total_products 
  FROM zepto;
  ```
* **Analysis Insight:** The dataset contains exactly **3,732 products**.

#### 1.2 Quick Data Preview
* **Goal / Business Objective:** Perform a rapid visual inspection of the dataset structure, columns, and data types.
* **How It Was Solved:** We queried all columns using `SELECT *` and limited the result set to the first 10 rows using `LIMIT 10`.
* **SQL Query:**
  ```sql
  SELECT * 
  FROM zepto 
  LIMIT 10;
  ```

#### 1.3 Find Unique Categories
* **Goal / Business Objective:** Identify the unique categories of products sold in the store to evaluate catalog diversity.
* **How It Was Solved:** We used the `DISTINCT` keyword on the `category` column and ordered them alphabetically using `ORDER BY category ASC`.
* **SQL Query:**
  ```sql
  SELECT DISTINCT category 
  FROM zepto 
  ORDER BY category ASC;
  ```
* **Analysis Insight:** There are **14 unique product categories** ranging from Beverages to Personal Care.

#### 1.4 Stock Availability Check
* **Goal / Business Objective:** Measure the proportion of in-stock versus out-of-stock products to assess inventory health.
* **How It Was Solved:** We grouped the data by the boolean column `outOfStock` and counted the rows using `COUNT(sku_id)`.
* **SQL Query:**
  ```sql
  SELECT 
      outOfStock, 
      COUNT(sku_id) AS product_count 
  FROM zepto 
  GROUP BY outOfStock;
  ```
* **Analysis Insight:** 
  * **In Stock:** 3,279 products (87.9%)
  * **Out of Stock:** 453 products (12.1%)

#### 1.5 Products with Multiple SKUs
* **Goal / Business Objective:** Detect if certain product names are mapped to multiple Stock Keeping Units (SKUs), which suggests product variations (e.g., different sizes) or duplicate entries.
* **How It Was Solved:** We grouped by `name`, counted the occurrences of `sku_id` per group, filtered for names appearing more than once using `HAVING COUNT(sku_id) > 1`, and ordered the output in descending order.
* **SQL Query:**
  ```sql
  SELECT 
      name, 
      COUNT(sku_id) AS sku_count
  FROM zepto
  GROUP BY name
  HAVING COUNT(sku_id) > 1
  ORDER BY sku_count DESC;
  ```

#### 1.6 Integrity Check: Scan for NULL Values
* **Goal / Business Objective:** Ensure data quality by scanning critical columns for missing or null values.
* **How It Was Solved:** We used the `IS NULL` operator chained with logical `OR` conditions across all key fields.
* **SQL Query:**
  ```sql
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
  ```

---

### 🧹 PART 2: DATA CLEANING

#### 2.1 Identify Pricing Anomalies
* **Goal / Business Objective:** Identify records where products are priced at zero, which represents system logging errors or incorrect database uploads.
* **How It Was Solved:** We queried rows where `mrp = 0` or `discountedSellingPrice = 0` using a basic `WHERE` clause.
* **SQL Query:**
  ```sql
  SELECT * 
  FROM zepto 
  WHERE mrp = 0 
     OR discountedSellingPrice = 0;
  ```

#### 2.2 Delete Invalid Pricing Records
* **Goal / Business Objective:** Remove products with an MRP of zero to ensure they don't skew average price and revenue calculations.
* **How It Was Solved:** We executed a `DELETE` statement targeting records where `mrp = 0.0`.
* **SQL Query:**
  ```sql
  DELETE FROM zepto 
  WHERE mrp = 0.0;
  ```

#### 2.3 Convert Prices: Paise to Rupees
* **Goal / Business Objective:** Convert database price representations from paise (cents equivalent) to rupees (standard currency units) to represent human-readable financial figures.
* **How It Was Solved:** We updated the `mrp` and `discountedSellingPrice` columns in place by dividing their values by `100.0`.
* **SQL Query:**
  ```sql
  UPDATE zepto
  SET mrp = mrp / 100.0,
      discountedSellingPrice = discountedSellingPrice / 100.0;
  ```

#### 2.4 Verify Updated Prices
* **Goal / Business Objective:** Confirm the math operation executed during the update statement was successful and did not corrupt pricing data.
* **How It Was Solved:** We queried a preview limit of `mrp` and `discountedSellingPrice` columns.
* **SQL Query:**
  ```sql
  SELECT 
      mrp, 
      discountedSellingPrice 
  FROM zepto
  LIMIT 10;
  ```

---

### 📊 PART 3: DATA ANALYSIS

#### Q1: Top 10 Best-Value Products (By Discount Percentage)
* **Goal / Business Objective:** Find products offering the highest markdown percentages to display on the app's promotional banner or "Deals of the Day".
* **How It Was Solved:** We selected distinct names, MRPs, and discount percentages, sorted them in descending order by `discountPercent`, and limited the results to `10`.
* **SQL Query:**
  ```sql
  SELECT DISTINCT 
      name, 
      mrp, 
      discountPercent
  FROM zepto
  ORDER BY discountPercent DESC
  LIMIT 10;
  ```

#### Q2: High-Value Out-of-Stock Products
* **Goal / Business Objective:** Highlight high-ticket items (priced over 300 rupees) that are currently out of stock. These represent lost high-margin revenue and should be prioritized for restocking.
* **How It Was Solved:** We filtered for products where `outOfStock = TRUE` and `mrp > 300`, then ordered them by `mrp` descending.
* **SQL Query:**
  ```sql
  SELECT DISTINCT 
      name, 
      mrp
  FROM zepto
  WHERE outOfStock = TRUE 
    AND mrp > 300
  ORDER BY mrp DESC;
  ```

#### Q3: Estimated Revenue per Category
* **Goal / Business Objective:** Calculate the total potential sales value of the current inventory grouped by category to understand where capital is locked.
* **How It Was Solved:** We calculated `discountedSellingPrice * availableQuantity` for each product, aggregated the sum using `SUM()`, grouped by `category`, and sorted the list in descending order to put high-value categories first.
* **SQL Query:**
  ```sql
  SELECT 
      category,
      SUM(discountedSellingPrice * availableQuantity) AS total_revenue
  FROM zepto
  GROUP BY category
  ORDER BY total_revenue DESC;
  ```
* **Top Revenue Category Insights:**
  * **Cooking Essentials & Munchies:** Leading inventory value of **337,369.00 Rupees** each.
  * **Paan Corner & Personal Care:** High locked capital of **270,849.00 Rupees** each.
  * **Fruits & Vegetables:** Lowest locked inventory value at **10,846.00 Rupees** (due to rapid turnover and perishability).

#### Q4: Premium Products with Low Discounts
* **Goal / Business Objective:** Identify premium products (priced above 500 rupees) that have low discounts (under 10%). This is helpful for marketing audits to see if premium items can be discounted to accelerate sales velocity.
* **How It Was Solved:** We used a `WHERE` filter for `mrp > 500` and `discountPercent < 10`, sorted by price and discount in descending order.
* **SQL Query:**
  ```sql
  SELECT DISTINCT 
      name, 
      mrp, 
      discountPercent
  FROM zepto
  WHERE mrp > 500 
    AND discountPercent < 10
  ORDER BY mrp DESC, discountPercent DESC;
  ```

#### Q5: Top 5 Highest-Discount Categories
* **Goal / Business Objective:** Find the categories offering the highest average discounts to understand which segments are heavily promotional.
* **How It Was Solved:** We computed the average discount using `AVG(discountPercent)`, rounded it to 2 decimal places using `ROUND()`, grouped by `category`, ordered descending, and took the top 5.
* **SQL Query:**
  ```sql
  SELECT 
      category,
      ROUND(AVG(discountPercent), 2) AS avg_discount
  FROM zepto
  GROUP BY category
  ORDER BY avg_discount DESC
  LIMIT 5;
  ```
* **Top 5 Promotional Categories:**
  1. **Fruits & Vegetables:** 15.46% average discount
  2. **Meats, Fish & Eggs:** 11.03% average discount
  3. **Ice Cream & Desserts:** 8.32% average discount
  4. **Packaged Food:** 8.32% average discount
  5. **Chocolates & Candies:** 8.32% average discount

#### Q6: Price per Gram for Large Products (Weight >= 100g)
* **Goal / Business Objective:** Analyze value-for-money by finding the unit cost (price per gram) for bulk/large products (100 grams or heavier).
* **How It Was Solved:** We calculated `discountedSellingPrice / weightInGms` and rounded to 4 decimal places for precision, filtering out items lighter than 100g. We sorted by unit cost ascending to find the cheapest value-per-gram products.
* **SQL Query:**
  ```sql
  SELECT DISTINCT 
      name, 
      weightInGms, 
      discountedSellingPrice,
      ROUND(discountedSellingPrice / weightInGms, 4) AS price_per_gram
  FROM zepto
  WHERE weightInGms >= 100
  ORDER BY price_per_gram ASC;
  ```

#### Q7: Weight Segment Categorization
* **Goal / Business Objective:** Categorize products into weight groups (`Low` for under 1kg, `Medium` for 1-5kg, and `Bulk` for 5kg and above) to support delivery courier assignments (e.g., bikes vs. mini-vans) and logistics planning.
* **How It Was Solved:** We implemented a `CASE` statement to evaluate the conditional boundaries on `weightInGms`.
* **SQL Query:**
  ```sql
  SELECT DISTINCT 
      name, 
      weightInGms,
      CASE 
          WHEN weightInGms < 1000 THEN 'Low'
          WHEN weightInGms < 5000 THEN 'Medium'
          ELSE 'Bulk'
      END AS weight_category
  FROM zepto;
  ```

#### Q8: Total Stock Weight per Category
* **Goal / Business Objective:** Calculate the total physical weight of current stock grouped by category to plan warehouse shelf load distribution and delivery fleet requirements.
* **How It Was Solved:** We calculated `weightInGms * availableQuantity` for each product, aggregated the sum using `SUM()`, grouped by category, and ordered in descending order.
* **SQL Query:**
  ```sql
  SELECT 
      category,
      SUM(weightInGms * availableQuantity) AS total_weight
  FROM zepto
  GROUP BY category
  ORDER BY total_weight DESC;
  ```

---

## 📈 Executive Summary of Data Insights

### 1. Inventory Asset Allocation
* Total capital tied up in stock across all categories is substantial. **Cooking Essentials** and **Munchies** hold the highest financial weight (each representing over 337k Rupees in inventory value), while fresh produce like **Fruits & Vegetables** holds low inventory value (10.8k Rupees) to prevent spoilage.

### 2. Promotional Strategy
* Fresh produce is heavily discounted, with **Fruits & Vegetables** leading at a **15.46% average discount** and **Meats, Fish & Eggs** at **11.03%**. 
* On the other hand, non-perishable categories like **Home & Cleaning** have the lowest promotional rates (average **5.68%** discount).

### 3. Out-Of-Stock Revenue Risk
* Approximately **12.1%** (453 products) of the store catalog is out of stock. Products with high MRP (>300 Rupees) that are out of stock represent immediately addressable revenue losses. Supply chain planning should prioritize restocking these items.

---
*Developed for Zepto E-Commerce SQL Data Analysis. All queries are fully optimized and standard SQL compliant.*
