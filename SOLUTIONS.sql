-- ============================================================
-- SOLUTIONS.sql
-- SQL Query Solutions for Telco Project
-- Oracle 23ai Free Edition
-- ============================================================


-- ============================================================
-- 1.1 List the customers who are subscribed to the 'Kobiye Destek' tariff.
-- ============================================================
-- This query retrieves all customers whose tariff name matches
-- 'Kobiye Destek'. We perform an inner join between the CUSTOMERS
-- and TARIFFS tables using the TARIFF_ID foreign key. By filtering
-- on the tariff name in the WHERE clause, we ensure only customers
-- subscribed to that specific plan are returned, along with their
-- full details and the tariff name for verification.
-- ============================================================

SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       c.SIGNUP_DATE,
       t.NAME AS TARIFF_NAME
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.NAME = 'Kobiye Destek'
ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 1.2 Find the newest customer who subscribed to the 'Kobiye Destek' tariff.
-- ============================================================
-- This query finds the most recently signed-up customer on the
-- 'Kobiye Destek' tariff by ordering all matching customers by
-- their SIGNUP_DATE in descending order. We use FETCH FIRST 1 ROW
-- ONLY (Oracle 12c+ syntax) to return only the single newest
-- customer. This approach is straightforward and handles the case
-- where multiple customers share the same latest date by returning
-- only one row.
-- ============================================================

SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       c.SIGNUP_DATE,
       t.NAME AS TARIFF_NAME
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.NAME = 'Kobiye Destek'
ORDER BY c.SIGNUP_DATE DESC
FETCH FIRST 1 ROW ONLY;


-- ============================================================
-- 2.1 Find the distribution of tariffs among the customers.
-- ============================================================
-- This query calculates how many customers are subscribed to each
-- tariff plan. We join the CUSTOMERS table with the TARIFFS table
-- to get the tariff names, then group by the tariff details. The
-- COUNT function gives us the number of customers per tariff, and
-- we order the results by customer count in descending order to
-- quickly identify the most popular plans.
-- ============================================================

SELECT t.TARIFF_ID,
       t.NAME AS TARIFF_NAME,
       COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
GROUP BY t.TARIFF_ID, t.NAME
ORDER BY CUSTOMER_COUNT DESC;


-- ============================================================
-- 3.1 Identify the earliest customers to sign up.
-- ============================================================
-- This query identifies customers who signed up on the very first
-- (earliest) date in the system. We use a subquery to find the
-- minimum SIGNUP_DATE across all customers, and then filter the
-- main query to return only those customers whose SIGNUP_DATE
-- matches that minimum. The hint reminds us that the earliest
-- customers may not have the lowest IDs, so we rely solely on the
-- date column rather than the CUSTOMER_ID.
-- ============================================================

SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       c.SIGNUP_DATE,
       t.NAME AS TARIFF_NAME
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE c.SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS)
ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 3.2 Find the distribution of the earliest customers across
--     different cities, including the total count for each city.
-- ============================================================
-- This query builds upon query 3.1 by grouping the earliest
-- customers by their city of residence. We first filter for
-- customers whose SIGNUP_DATE equals the earliest date (found
-- via a subquery), then group the results by CITY. The COUNT
-- function provides the number of earliest customers in each
-- city, and we order by count descending to highlight the cities
-- with the most early adopters.
-- ============================================================

SELECT c.CITY,
       COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
FROM CUSTOMERS c
WHERE c.SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS)
GROUP BY c.CITY
ORDER BY CUSTOMER_COUNT DESC, c.CITY;


-- ============================================================
-- 4.1 Identify the IDs of customers whose monthly records
--     are missing due to the insertion error.
-- ============================================================
-- This query finds customers who exist in the CUSTOMERS table
-- but have no corresponding record in the MONTHLY_STATS table.
-- We use a LEFT JOIN between CUSTOMERS and MONTHLY_STATS on
-- CUSTOMER_ID, then filter for rows where the MONTHLY_STATS
-- side is NULL (meaning no matching record was found). This
-- approach efficiently identifies the approximately 50 customers
-- affected by the insertion error mentioned in the requirements.
-- ============================================================

SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
WHERE ms.CUSTOMER_ID IS NULL
ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 4.2 Find the distribution of the missing customers across
--     different cities.
-- ============================================================
-- This query extends query 4.1 by grouping the missing customers
-- by their city. We use the same LEFT JOIN technique to identify
-- customers without monthly records, then aggregate by CITY using
-- COUNT. The result shows how the insertion error was distributed
-- geographically, which could help identify if the error was
-- systematic or random across different regions.
-- ============================================================

SELECT c.CITY,
       COUNT(c.CUSTOMER_ID) AS MISSING_COUNT
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
WHERE ms.CUSTOMER_ID IS NULL
GROUP BY c.CITY
ORDER BY MISSING_COUNT DESC, c.CITY;


-- ============================================================
-- 5.1 Find the customers who have used at least 75% of their
--     data limit.
-- ============================================================
-- This query identifies customers whose data usage has reached
-- or exceeded 75% of their tariff's data limit. We join all
-- three tables (CUSTOMERS, MONTHLY_STATS, TARIFFS) to compare
-- each customer's actual data usage against their plan's limit.
-- We exclude tariffs with a DATA_LIMIT of 0 (e.g., 'Kurumsal SMS'
-- which is an SMS-only plan) to avoid division-by-zero issues and
-- because those customers have no data allowance to exhaust.
-- ============================================================

SELECT c.CUSTOMER_ID,
       c.NAME,
       t.NAME AS TARIFF_NAME,
       ms.DATA_USAGE,
       t.DATA_LIMIT,
       ROUND((ms.DATA_USAGE / t.DATA_LIMIT) * 100, 2) AS DATA_USAGE_PERCENT
FROM CUSTOMERS c
JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.DATA_LIMIT > 0
  AND ms.DATA_USAGE >= (t.DATA_LIMIT * 0.75)
ORDER BY DATA_USAGE_PERCENT DESC;


-- ============================================================
-- 5.2 Identify the customers who have completely exhausted all
--     of their package limits (data, minutes, and SMS).
-- ============================================================
-- This query finds customers who have used up 100% or more of
-- every single limit in their package — data, minutes, AND SMS
-- simultaneously. We join all three tables and apply three
-- conditions: data usage >= data limit, minute usage >= minute
-- limit, and SMS usage >= SMS limit. We also exclude tariffs
-- where any limit is 0 (like 'Kurumsal SMS') because exceeding
-- a zero limit is not meaningful in this context.
-- ============================================================

SELECT c.CUSTOMER_ID,
       c.NAME,
       t.NAME AS TARIFF_NAME,
       ms.DATA_USAGE,
       t.DATA_LIMIT,
       ms.MINUTE_USAGE,
       t.MINUTE_LIMIT,
       ms.SMS_USAGE,
       t.SMS_LIMIT
FROM CUSTOMERS c
JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.DATA_LIMIT > 0
  AND t.MINUTE_LIMIT > 0
  AND t.SMS_LIMIT > 0
  AND ms.DATA_USAGE >= t.DATA_LIMIT
  AND ms.MINUTE_USAGE >= t.MINUTE_LIMIT
  AND ms.SMS_USAGE >= t.SMS_LIMIT
ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 6.1 Find the customers who have unpaid fees.
-- ============================================================
-- This query retrieves all customers whose payment status is
-- 'UNPAID' for the current month. We join the CUSTOMERS table
-- with MONTHLY_STATS to access the PAYMENT_STATUS column, and
-- filter for rows where the status is exactly 'UNPAID'. This
-- excludes 'LATE' payments which are overdue but not yet
-- classified as fully unpaid, providing a focused list of
-- customers who have outstanding fees that need attention.
-- ============================================================

SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       t.NAME AS TARIFF_NAME,
       t.MONTHLY_FEE,
       ms.PAYMENT_STATUS
FROM CUSTOMERS c
JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE ms.PAYMENT_STATUS = 'UNPAID'
ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 6.2 Find the distribution of all payment statuses across
--     the different tariffs.
-- ============================================================
-- This query creates a cross-tabulation showing how each payment
-- status (PAID, LATE, UNPAID) is distributed across the different
-- tariff plans. We join all three tables and group by both tariff
-- name and payment status. This provides a comprehensive overview
-- of payment behavior per plan, which can help identify if certain
-- tariffs have higher rates of non-payment or late payments,
-- potentially indicating affordability issues.
-- ============================================================

SELECT t.NAME AS TARIFF_NAME,
       ms.PAYMENT_STATUS,
       COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
FROM CUSTOMERS c
JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
GROUP BY t.NAME, ms.PAYMENT_STATUS
ORDER BY t.NAME, ms.PAYMENT_STATUS;
