
-- =============================================================
-- SECTION 1: DATA CLEANING
-- =============================================================

-- ---------------------------------------------------------------
-- 1A. Impute MEAN for: WarehouseToHome, HourSpendOnApp,
--     OrderAmountHikeFromlastYear, DaySinceLastOrder
-- ---------------------------------------------------------------
UPDATE customer_churn
SET WarehouseToHome = (SELECT ROUND(AVG(WarehouseToHome)) FROM (SELECT WarehouseToHome FROM customer_churn WHERE WarehouseToHome IS NOT NULL) AS t)
WHERE WarehouseToHome IS NULL;

UPDATE customer_churn
SET HourSpendOnApp = (SELECT ROUND(AVG(HourSpendOnApp)) FROM (SELECT HourSpendOnApp FROM customer_churn WHERE HourSpendOnApp IS NOT NULL) AS t)
WHERE HourSpendOnApp IS NULL;

UPDATE customer_churn
SET OrderAmountHikeFromlastYear = (SELECT ROUND(AVG(OrderAmountHikeFromlastYear)) FROM (SELECT OrderAmountHikeFromlastYear FROM customer_churn WHERE OrderAmountHikeFromlastYear IS NOT NULL) AS t)
WHERE OrderAmountHikeFromlastYear IS NULL;

UPDATE customer_churn
SET DaySinceLastOrder = (SELECT ROUND(AVG(DaySinceLastOrder)) FROM (SELECT DaySinceLastOrder FROM customer_churn WHERE DaySinceLastOrder IS NOT NULL) AS t)
WHERE DaySinceLastOrder IS NULL;

-- ---------------------------------------------------------------
-- 1B. Impute MODE for: Tenure, CouponUsed, OrderCount
-- ---------------------------------------------------------------

-- Tenure mode
UPDATE customer_churn 
SET 
    Tenure = (SELECT 
            Tenure
        FROM
            (SELECT 
                Tenure, COUNT(*) AS freq
            FROM
                customer_churn
            WHERE
                Tenure IS NOT NULL
            GROUP BY Tenure
            ORDER BY freq DESC
            LIMIT 1) AS t)
WHERE
    Tenure IS NULL;

-- CouponUsed mode
UPDATE customer_churn
SET CouponUsed = (
    SELECT CouponUsed FROM (
        SELECT CouponUsed, COUNT(*) AS freq
        FROM customer_churn
        WHERE CouponUsed IS NOT NULL
        GROUP BY CouponUsed
        ORDER BY freq DESC
        LIMIT 1
    ) AS t
)
WHERE CouponUsed IS NULL;

-- OrderCount mode
UPDATE customer_churn
SET OrderCount = (
    SELECT OrderCount FROM (
        SELECT OrderCount, COUNT(*) AS freq
        FROM customer_churn
        WHERE OrderCount IS NOT NULL
        GROUP BY OrderCount
        ORDER BY freq DESC
        LIMIT 1
    ) AS t
)
WHERE OrderCount IS NULL;

-- ---------------------------------------------------------------
-- 1C. Handle Outliers: Delete rows where WarehouseToHome > 100
-- ---------------------------------------------------------------

DELETE FROM customer_churn
WHERE WarehouseToHome > 100;

-- ---------------------------------------------------------------
-- 1D. Fix Inconsistencies in PreferredLoginDevice & PreferedOrderCat
-- ---------------------------------------------------------------

UPDATE customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';

UPDATE customer_churn
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';

-- ---------------------------------------------------------------
-- 1E. Standardize PreferredPaymentMode values
-- ---------------------------------------------------------------
SET SQL_SAFE_UPDATES = 0;

UPDATE customer_churn
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';

UPDATE customer_churn
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';

-- =============================================================
-- SECTION 2: DATA TRANSFORMATION
-- =============================================================

-- ---------------------------------------------------------------
-- 2A. Rename Columns
-- ---------------------------------------------------------------

ALTER TABLE customer_churn
    RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;

ALTER TABLE customer_churn
    RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;

-- ---------------------------------------------------------------
-- 2B. Create New Columns: ComplaintReceived and ChurnStatus
-- ---------------------------------------------------------------

ALTER TABLE customer_churn
    ADD COLUMN ComplaintReceived VARCHAR(3),
    ADD COLUMN ChurnStatus VARCHAR(10);

UPDATE customer_churn
SET ComplaintReceived = CASE WHEN Complain = 1 THEN 'Yes' ELSE 'No' END;

UPDATE customer_churn
SET ChurnStatus = CASE WHEN Churn = 1 THEN 'Churned' ELSE 'Active' END;

-- ---------------------------------------------------------------
-- 2C. Drop Original Columns: Churn and Complain
-- ---------------------------------------------------------------

ALTER TABLE customer_churn
    DROP COLUMN Churn,
    DROP COLUMN Complain;

-- =============================================================
-- SECTION 3: DATA EXPLORATION AND ANALYSIS
-- =============================================================

-- ---------------------------------------------------------------
-- Q1. Count of Churned and Active customers
-- ---------------------------------------------------------------
SELECT ChurnStatus, COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY ChurnStatus;

-- ---------------------------------------------------------------
-- Q2. Average Tenure and Total Cashback Amount of Churned customers
-- ---------------------------------------------------------------
SELECT
    ROUND(AVG(Tenure), 2)        AS AvgTenure,
    SUM(CashbackAmount)          AS TotalCashbackAmount
FROM customer_churn
WHERE ChurnStatus = 'Churned';

-- ---------------------------------------------------------------
-- Q3. Percentage of Churned customers who complained
-- ---------------------------------------------------------------
SELECT
    ROUND(
        COUNT(CASE WHEN ComplaintReceived = 'Yes' THEN 1 END) * 100.0 / COUNT(*),
        2
    ) AS PctChurnedWithComplaint
FROM customer_churn
WHERE ChurnStatus = 'Churned';

-- ---------------------------------------------------------------
-- Q4. City tier with highest churned customers whose preferred
--     order category is 'Laptop & Accessory'
-- ---------------------------------------------------------------
SELECT CityTier, COUNT(*) AS ChurnedCount
FROM customer_churn
WHERE ChurnStatus = 'Churned'
  AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY ChurnedCount DESC
LIMIT 1;

-- ---------------------------------------------------------------
-- Q5. Most preferred payment mode among Active customers
-- ---------------------------------------------------------------
SELECT PreferredPaymentMode, COUNT(*) AS ModeCount
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY ModeCount DESC
LIMIT 1;

-- ---------------------------------------------------------------
-- Q6. Total order amount hike from last year for customers
--     who are Single and prefer Mobile Phones for ordering
-- ---------------------------------------------------------------
SELECT SUM(OrderAmountHikeFromlastYear) AS TotalOrderAmountHike
FROM customer_churn
WHERE MaritalStatus = 'Single'
  AND PreferredOrderCat = 'Mobile Phone';

-- ---------------------------------------------------------------
-- Q7. Average number of devices registered among customers
--     who used UPI as their preferred payment mode
-- ---------------------------------------------------------------
SELECT ROUND(AVG(NumberOfDeviceRegistered), 2) AS AvgDevicesRegistered
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';

-- ---------------------------------------------------------------
-- Q8. City tier with the highest number of customers
-- ---------------------------------------------------------------
SELECT CityTier, COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY CityTier
ORDER BY CustomerCount DESC
LIMIT 1;

-- ---------------------------------------------------------------
-- Q9. Gender that utilized the highest number of coupons
-- ---------------------------------------------------------------
SELECT Gender, SUM(CouponUsed) AS TotalCoupons
FROM customer_churn
GROUP BY Gender
ORDER BY TotalCoupons DESC
LIMIT 1;

-- ---------------------------------------------------------------
-- Q10. Number of customers and maximum hours spent on app
--      in each preferred order category
-- ---------------------------------------------------------------
SELECT
    PreferredOrderCat,
    COUNT(*)               AS NumberOfCustomers,
    MAX(HoursSpentOnApp)   AS MaxHoursSpentOnApp
FROM customer_churn
GROUP BY PreferredOrderCat;

-- ---------------------------------------------------------------
-- Q11. Total order count for customers who prefer Credit Cards
--      and have the maximum satisfaction score
-- ---------------------------------------------------------------
SELECT SUM(OrderCount) AS TotalOrderCount
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
  AND SatisfactionScore = (SELECT MAX(SatisfactionScore) FROM customer_churn);

-- ---------------------------------------------------------------
-- Q12. Average satisfaction score of customers who have complained
-- ---------------------------------------------------------------
SELECT ROUND(AVG(SatisfactionScore), 2) AS AvgSatisfactionScore
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

-- ---------------------------------------------------------------
-- Q13. Preferred order category among customers who used
--      more than 5 coupons
-- ---------------------------------------------------------------
SELECT DISTINCT PreferredOrderCat
FROM customer_churn
WHERE CouponUsed > 5;

-- ---------------------------------------------------------------
-- Q14. Top 3 preferred order categories with highest average
--      cashback amount
-- ---------------------------------------------------------------
SELECT PreferredOrderCat, ROUND(AVG(CashbackAmount), 2) AS AvgCashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY AvgCashback DESC
LIMIT 3;

-- ---------------------------------------------------------------
-- Q15. Preferred payment modes of customers whose average tenure
--      is 10 months and have placed more than 500 orders
-- ---------------------------------------------------------------
SELECT PreferredPaymentMode
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING ROUND(AVG(Tenure)) = 10
   AND SUM(OrderCount) > 500;

-- ---------------------------------------------------------------
-- Q16. Categorize customers by warehouse-to-home distance and
--      display churn status breakdown for each distance category
-- ---------------------------------------------------------------
SELECT
    CASE
        WHEN WarehouseToHome <= 5  THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE                            'Far Distance'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY DistanceCategory, ChurnStatus;

-- ---------------------------------------------------------------
-- Q17. Order details of married customers in City Tier-1 whose
--      order count is above the overall average
-- ---------------------------------------------------------------
SELECT
    CustomerID,
    Tenure,
    CityTier,
    MaritalStatus,
    OrderCount,
    PreferredPaymentMode,
    PreferredOrderCat
FROM customer_churn
WHERE MaritalStatus = 'Married'
  AND CityTier = 1
  AND OrderCount > (SELECT AVG(OrderCount) FROM customer_churn);

-- ---------------------------------------------------------------
-- Q18a. Create customer_returns table and insert data
-- ---------------------------------------------------------------
CREATE TABLE customer_returns (
    ReturnID     INT PRIMARY KEY,
    CustomerID   INT,
    ReturnDate   DATE,
    RefundAmount INT
);

INSERT INTO customer_returns (ReturnID, CustomerID, ReturnDate, RefundAmount) VALUES
    (1001, 50022, '2023-01-01', 2130),
    (1002, 50316, '2023-01-23', 2000),
    (1003, 51099, '2023-02-14', 2290),
    (1004, 52321, '2023-03-08', 2510),
    (1005, 52928, '2023-03-20', 3000),
    (1006, 53749, '2023-04-17', 1740),
    (1007, 54206, '2023-04-21', 3250),
    (1008, 54838, '2023-04-30', 1990);

-- ---------------------------------------------------------------
-- Q18b. Return details with customer details of those who
--       churned AND made complaints
-- ---------------------------------------------------------------
SELECT
    cr.ReturnID,
    cr.CustomerID,
    cr.ReturnDate,
    cr.RefundAmount,
    cc.Tenure,
    cc.PreferredLoginDevice,
    cc.CityTier,
    cc.PreferredPaymentMode,
    cc.Gender,
    cc.PreferredOrderCat,
    cc.SatisfactionScore,
    cc.MaritalStatus,
    cc.ChurnStatus,
    cc.ComplaintReceived
FROM customer_returns cr
JOIN customer_churn cc
    ON cr.CustomerID = cc.CustomerID
WHERE cc.ChurnStatus = 'Churned'
  AND cc.ComplaintReceived = 'Yes';

-- =============================================================
-- END OF PROJECT
-- =============================================================
