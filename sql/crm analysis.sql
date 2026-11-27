CREATE DATABASE customer_segmentation;

USE customer_segmentation;

SELECT DATABASE();

USE customer_segmentation;

CREATE TABLE retail_transactions (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description TEXT,
    Quantity INT,
    InvoiceDate DATETIME,
    UnitPrice DECIMAL(12,2),
    CustomerID INT,
    Country VARCHAR(100),
    Revenue DECIMAL(14,2)
);

USE customer_segmentation;

SELECT COUNT(*) AS total_customers
FROM rfm_customers;


SELECT
    Customer_Segment,
    COUNT(*) AS customer_count
FROM rfm_customers
GROUP BY Customer_Segment
ORDER BY customer_count DESC;

SELECT *
FROM rfm_customers
LIMIT 10;

-- 6.4.1 Revenue Contribution by Customer Segment
-- Objective: Identify the highest revenue-generating
-- customer segments for business decision-making.

SELECT
    Customer_Segment,
    COUNT(*) AS Total_Customers,
    ROUND(SUM(Monetary), 2) AS Total_Revenue,
    ROUND(AVG(Monetary), 2) AS Average_Customer_Value
FROM rfm_customers
GROUP BY Customer_Segment
ORDER BY Total_Revenue DESC;

-- 6.4.2 Percentage Revenue Contribution

SELECT
    Customer_Segment,
    ROUND(SUM(Monetary), 2) AS Total_Revenue,
    ROUND(
        SUM(Monetary) * 100.0 /
        (SELECT SUM(Monetary) FROM rfm_customers),
        2
    ) AS Revenue_Percentage
FROM rfm_customers
GROUP BY Customer_Segment
ORDER BY Revenue_Percentage DESC;

-- 6.4.3 Top 10 High-Value Customers
-- Objective: Identify customers with the highest
-- historical spending to support VIP and loyalty strategies.

SELECT
    CustomerID,
    Recency,
    Frequency,
    ROUND(Monetary, 2) AS Total_Spending,
    RFM_Score,
    Customer_Segment
FROM rfm_customers
ORDER BY Monetary DESC
LIMIT 10;

-- 6.4.4 At-Risk Customer Analysis
-- Objective: Identify customers with low Recency scores
-- but relatively high Frequency scores.
-- Business goal: Develop customer retention campaigns.

SELECT
    CustomerID,
    Recency,
    Frequency,
    ROUND(Monetary, 2) AS Total_Spending,
    RFM_Score,
    Customer_Segment
FROM rfm_customers
WHERE Customer_Segment = 'At Risk'
ORDER BY Monetary DESC
LIMIT 20;

SELECT
    COUNT(*) AS At_Risk_Customers,
    ROUND(AVG(Recency), 2) AS Average_Recency,
    ROUND(AVG(Frequency), 2) AS Average_Frequency,
    ROUND(SUM(Monetary), 2) AS Total_Revenue
FROM rfm_customers
WHERE Customer_Segment = 'At Risk';

SELECT
    CASE
        WHEN Frequency = 1 THEN 'One-Time Customers'
        ELSE 'Repeat Customers'
    END AS Customer_Type,

    COUNT(*) AS Total_Customers,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM rfm_customers),
        2
    ) AS Customer_Percentage

FROM rfm_customers
GROUP BY Customer_Type;

-- 6.5.1 High-Value Customer Analysis using CTE
-- Objective: Identify customers whose spending
-- is higher than the average customer spending.

WITH customer_average AS (
    SELECT AVG(Monetary) AS avg_spending
    FROM rfm_customers
)

SELECT
    CustomerID,
    Monetary,
    Frequency,
    Customer_Segment
FROM rfm_customers
WHERE Monetary > (
    SELECT avg_spending
    FROM customer_average
)
ORDER BY Monetary DESC;

-- 6.5.2 Customer Ranking using Window Functions
-- Objective: Rank customers based on monetary value.

SELECT
    CustomerID,
    Monetary,
    Customer_Segment,

    RANK() OVER (
        ORDER BY Monetary DESC
    ) AS Customer_Rank

FROM rfm_customers
LIMIT 20;

-- 6.5.3 Segment-wise Customer Ranking
-- Objective: Identify the top five customers
-- by spending within each customer segment.

WITH ranked_customers AS (

    SELECT
        CustomerID,
        Customer_Segment,
        Monetary,

        ROW_NUMBER() OVER (
            PARTITION BY Customer_Segment
            ORDER BY Monetary DESC
        ) AS customer_rank

    FROM rfm_customers
)

SELECT *
FROM ranked_customers
WHERE customer_rank <= 5
ORDER BY Customer_Segment, customer_rank;

SELECT
    COUNT(*) AS Total_Customers,
    ROUND(SUM(Monetary), 2) AS Total_Revenue,
    ROUND(AVG(Monetary), 2) AS Average_Customer_Value,
    ROUND(AVG(Frequency), 2) AS Average_Frequency,
    ROUND(AVG(Recency), 2) AS Average_Recency
FROM rfm_customers;
