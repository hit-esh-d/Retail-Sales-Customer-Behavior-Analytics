-- DATA CLEANING : Replace empty string '' with 'Unknown' in Location column of customers table
UPDATE customers
SET Location = 'Unkonown'
WHERE Location = ''

-- Identify duplicate transactions in sales table 
SELECT TransactionID,COUNT(*) AS traansaction_count
FROM sales
GROUP BY TransactionID
HAVING COUNT(*)>1;


-- Remove all the duplicate transactions in sales 
CREATE TABLE temp AS
SELECT DISTINCT TransactionID,CustomerID,ProductID,QuantityPurchased,TransactionDate,Price
FROM sales;

DROP TABLE sales;

ALTER TABLE temp
RENAME TO sales;

-- Identify the discrepancies in the price of the same product in "sales" and "products" tables and Update those discrepancies to match the price in both the tables.
SELECT  s.TransactionID,s.Price AS TransactionPrice,p.Price AS InventoryPrice
 FROM sales s JOIN products p ON s.ProductID=p.ProductID
 WHERE s.Price!=p.price;

 UPDATE sales s
 JOIN products p ON p.ProductID=s.ProductID
 SET s.Price=p.Price
 WHERE s.Price != p.Price;

 --Data Cleaning : Changing the Datatype of TransactionDate column from TEXT to DATE by creating a new column 'TransactionDate_updated'
 ALTER TABLE sales
-ADD COLUMN TransactionDate_updated DATE;

UPDATE sales
SET TransactionDate_updated=STR_TO_DATE(TransactionDate,"%d/%m/%y");

-- Summarize the total sales and quantities sold per product by the company.
SELECT ProductID,SUM(QuantityPurchased) AS TotalUnitsSold,SUM(QuantityPurchased*Price) AS TotalSales
FROM sales
GROUP BY ProductID
ORDER BY TotalSales DESC

-- Count the number of transactions per customer to understand purchase frequency.
SELECT CustomerID,COUNT(TransactionID) AS NumberOfTransactions
FROM sales_transaction
GROUP BY CustomerID
ORDER BY NumberOfTransactions DESC

-- Evaluate the performance of the product categories based on the total sales which help us understand the product categories which needs to be promoted in the marketing campaigns.
SELECT p.Category,SUM(s.QuantityPurchased) AS TotalUnitsSold,SUM(s.QuantityPurchased*s.Price) AS TotalSales
FROM sales s JOIN products p ON s.ProductID=p.ProductID
GROUP BY p.Category
ORDER BY TotalSales DESC

-- To find the top 10 products with the highest total sales revenue from the sales transactions. This will help the company to identify the High sales products which needs to be focused to increase the revenue of the company.
SELECT ProductID,SUM(QuantityPurchased*Price) AS TotalRevenue
FROM sales
GROUP BY ProductID
ORDER BY TotalRevenue DESC
LIMIT 10


-- To find the ten products with the least amount of units sold from the sales transactions, provided that at least one unit was sold for those products.
SELECT ProductID,SUM(QuantityPurchased) AS TotalUnitsSold
FROM sales
GROUP BY ProductID
HAVING SUM(QuantityPurchased)>1
ORDER BY TotalUnitsSold ASC
LIMIT 10


-- To understand the month on month growth rate of sales of the company which will help understand the growth trend of the company.
WITH TotalSales AS (
    SELECT MONTH(TransactionDate_updated) AS month,ROUND(SUM(QuantityPurchased*Price),2) AS total_sales
    FROM sales
    GROUP BY MONTH(TransactionDate_updated)
    ORDER BY month
),
PreviousSales AS (
    SELECT month,total_sales,LAG(total_sales)OVER() AS previous_month_sales
    FROM TotalSales
) 
SELECT month,total_sales,previous_month_sales,ROUND(((total_sales-previous_month_sales)/previous_month_sales)*100,2) AS mom_growth_percentage
FROM PreviousSales

-- Describes the number of transaction along with the total amount spent by each customer which are on the higher side and will help us understand the customers who are the high frequency purchase customers
SELECT CustomerID,COUNT(TransactionID) AS NumberOfTransactions,SUM(QuantityPurchased*Price) AS TotalSpent
FROM sales
GROUP BY CustomerID
HAVING COUNT(TransactionID)>10 AND SUM(QuantityPurchased*Price)>1000
ORDER BY TotalSpent DESC

-- Describes the number of transaction along with the total amount spent by each customer, which will help us understand the customers who are occasional customers or have low purchase frequency in the company.
SELECT CustomerID,COUNT(TransactionID) AS NumberOfTransactions,SUM(QuantityPurchased*Price) AS TotalSpent
FROM sales_transaction
GROUP BY CustomerID
HAVING COUNT(TransactionID)<=2
ORDER BY NumberOfTransactions ASC,TotalSpent DESC

-- Describes the total number of purchases made by each customer against each productID to understand the repeat customers in the company.
SELECT CustomerID,ProductID,COUNT(TransactionID) AS TimesPurchased
FROM sales
GROUP BY CustomerID,ProductID
HAVING COUNT(TransactionID)>1
ORDER BY TimesPurchased DESC

--  Describes the duration between the first and the last purchase of the customer in that particular company to understand the loyalty of the customer.
SELECT CustomerID,MIN(TransactionDate_updated) AS FirstPurchase,MAX(TransactionDate_updated) AS LastPurchase,DATEDIFF(MAX(TransactionDate_updated),MIN(TransactionDate_updated)) AS DaysBetweenPurchases
FROM sales
GROUP BY CustomerID
HAVING DATEDIFF(MAX(TransactionDate_updated),MIN(TransactionDate_updated)) >0
ORDER BY  DaysBetweenPurchases DESC

--  Segments customers based on the total quantity of products they have purchased. Also, counts the number of customers in each segment which will help us target a particular segment for marketing.
WITH temp AS (
    SELECT CustomerID,
    CASE
        WHEN SUM(QuantityPurchased) BETWEEN 1 AND 10 THEN "Low"
        WHEN SUM(QuantityPurchased) BETWEEN 11 AND 30 THEN "Med"
        WHEN SUM(QuantityPurchased) >30 THEN "High"
    END AS CustomerSegment
    FROM sales
    GROUP BY CustomerID
)
SELECT CustomerSegment,COUNT(*)
FROM temp
GROUP BY CustomerSegment