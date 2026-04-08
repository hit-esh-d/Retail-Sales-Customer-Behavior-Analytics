# Retail Sales & Customer Behavior Analytics 📊

## Project Overview
This project focuses on performing deep-dive exploratory data analysis (EDA) on a retail dataset containing over 5,000 transactions. Using SQL, I transformed raw, messy data into actionable business intelligence, focusing on customer segmentation, loyalty metrics, and sales growth trends.

## 🛠 Tech Stack
* **Language:** SQL (MySQL/PostgreSQL)
* **Tools:** GitHub, Database Management Systems
* **Key Techniques:** Data Cleaning, CTEs, Window Functions (`LAG`, `OVER`), Table Joins, and Data Type Conversions.

## 📁 Dataset Structure
The analysis is performed across three relational tables:
* **`sales`**: Transactional data including Product IDs, quantities, and dates.
* **`products`**: Inventory details, categories, and unit prices.
* **`customers`**: Demographics including age, gender, location, and join dates.

## 🚀 Key Features & Analysis
### 1. Data Cleaning & Integrity
* **Schema Optimization:** Converted `TransactionDate` from text strings to standardized `DATE` formats using `STR_TO_DATE`.
* **Data Validation:** Identified and resolved price discrepancies between the `sales` and `products` tables to ensure revenue accuracy.
* **Deduplication:** Engineered a workflow using temporary tables to identify and remove duplicate transaction records.
* **Handling Missing Values:** Standardized inconsistent location data (e.g., replacing empty strings with 'Unknown').

### 2. Advanced Analytical Queries
* **MoM Growth:** Calculated Month-over-Month sales growth percentages using `LAG()` window functions.
* **Customer Loyalty:** Analyzed the "lifespan" of a customer by calculating the duration between their first and last purchases.
* **Repeat Purchase Behavior:** Identified high-value customers by tracking the frequency of repeat purchases per product.

### 3. Business Logic & Segmentation
* Developed a **Customer Segmentation Model** using `CASE` logic to categorize users into "Low," "Med," and "High" tiers based on total quantity purchased. This enables targeted marketing strategies for different consumer groups.

## 📈 Sample Insight
The analysis revealed a subset of "High" volume customers who, despite making up a smaller percentage of the total count, account for a significant portion of repeat purchase revenue.

---
*Developed as part of a Data Analytics portfolio by Hitesh.*