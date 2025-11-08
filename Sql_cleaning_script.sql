-- 1️⃣ Clean and prepare data
DELETE FROM OnlineRetail
WHERE CustomerID IS NULL OR Quantity <= 0 OR UnitPrice <= 0;

-- 2️⃣ Trim text spaces
UPDATE OnlineRetail
SET Description = LTRIM(RTRIM(Description));

-- 3️⃣ Add calculated column Revenue
ALTER TABLE OnlineRetail ADD Revenue FLOAT;
UPDATE OnlineRetail
SET Revenue = Quantity * UnitPrice;

-- 4️⃣ Check the dataset summary
SELECT COUNT(*) AS TotalRows,
       COUNT(DISTINCT CustomerID) AS Customers,
       COUNT(DISTINCT InvoiceNo) AS Orders,
       SUM(Revenue) AS TotalRevenue
FROM OnlineRetail;

-- a. Top 5 countries by revenue
SELECT TOP 5 Country, SUM(Revenue) AS TotalRevenue
FROM OnlineRetail
GROUP BY Country
ORDER BY TotalRevenue DESC;

-- b. Top 10 best-selling products
SELECT TOP 10 Description, SUM(Quantity) AS TotalQuantity
FROM OnlineRetail
GROUP BY Description
ORDER BY TotalQuantity DESC;

-- c. Customers with 1 vs 2+ orders
SELECT 
    CASE WHEN NumOrders = 1 THEN '1 order' ELSE '2+ orders' END AS Segment,
    COUNT(CustomerID) AS NumCustomers
FROM (
    SELECT CustomerID, COUNT(DISTINCT InvoiceNo) AS NumOrders
    FROM OnlineRetail
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
) AS t
GROUP BY CASE WHEN NumOrders = 1 THEN '1 order' ELSE '2+ orders' END;

-- d. Average revenue per customer
SELECT AVG(CustomerRevenue) AS AvgRevenuePerCustomer
FROM (
    SELECT CustomerID, SUM(Revenue) AS CustomerRevenue
    FROM OnlineRetail
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
) AS t;

-- e. Cohort analysis: retention by first order month
WITH FirstOrder AS (
    SELECT CustomerID, FORMAT(MIN(InvoiceDate), 'yyyy-MM') AS FirstOrderMonth
    FROM OnlineRetail
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
),
OrdersByMonth AS (
    SELECT CustomerID, FORMAT(InvoiceDate, 'yyyy-MM') AS OrderMonth
    FROM OnlineRetail
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID, FORMAT(InvoiceDate, 'yyyy-MM')
)
SELECT 
    f.FirstOrderMonth,
    o.OrderMonth,
    COUNT(DISTINCT o.CustomerID) AS ActiveCustomers
FROM OrdersByMonth o
JOIN FirstOrder f ON o.CustomerID = f.CustomerID
WHERE o.OrderMonth >= f.FirstOrderMonth
GROUP BY f.FirstOrderMonth, o.OrderMonth
ORDER BY f.FirstOrderMonth, o.OrderMonth;

-- f. Average check and revenue by month
SELECT 
    FORMAT(InvoiceDate, 'yyyy-MM') AS Month,
    ROUND(SUM(Revenue) / COUNT(DISTINCT InvoiceNo), 2) AS AvgCheck,
    SUM(Revenue) AS TotalRevenue
FROM OnlineRetail
GROUP BY FORMAT(InvoiceDate, 'yyyy-MM')
ORDER BY Month;

-- g. Revenue by weekday
SELECT 
    DATENAME(WEEKDAY, InvoiceDate) AS WeekDay,
    DATEPART(WEEKDAY, InvoiceDate) AS WeekDayNum,
    ROUND(SUM(Revenue), 2) AS TotalRevenue
FROM OnlineRetail
WHERE Revenue > 0
GROUP BY DATENAME(WEEKDAY, InvoiceDate), DATEPART(WEEKDAY, InvoiceDate)
ORDER BY WeekDayNum;
