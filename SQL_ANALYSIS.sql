-- Create the database
CREATE DATABASE IF NOT EXISTS walmart_data;
USE walmart_data;
-- Drop and recreate the table
DROP TABLE IF EXISTS walmart_cleaned;

CREATE TABLE walmart_cleaned (
    invoice_id INT PRIMARY KEY,
    Branch VARCHAR(20) NOT NULL,
    City VARCHAR(50) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price FLOAT NOT NULL CHECK (unit_price >= 0),
    quantity INT NOT NULL CHECK (quantity >= 0),
    date DATE NOT NULL,
    time TIME NOT NULL,
    payment_method VARCHAR(20) NOT NULL,
    rating FLOAT CHECK (rating BETWEEN 0 AND 10),
    profit_margin FLOAT CHECK (profit_margin >= 0),
    day INT CHECK (day BETWEEN 1 AND 31),
    month INT CHECK (month BETWEEN 1 AND 12),
    weekday VARCHAR(15),
    hour INT CHECK (hour BETWEEN 0 AND 23),
    total_amount FLOAT NOT NULL CHECK (total_amount >= 0),
    rating_level VARCHAR(20),

    INDEX idx_city (City),
    INDEX idx_category (category),
    INDEX idx_payment (payment_method),
    INDEX idx_date (date)
);
SELECT * FROM WALMART_CLEANED;

-- Sample & Summary
SELECT * FROM walmart_cleaned;
SELECT COUNT(*) FROM walmart_cleaned;

-- Distincts
SELECT DISTINCT Branch FROM walmart_cleaned ORDER BY Branch;
SELECT COUNT(DISTINCT payment_method) FROM walmart_cleaned;
SELECT COUNT(DISTINCT City) FROM walmart_cleaned;

-- Counts
SELECT Branch, COUNT(*) AS Branch_Orders FROM walmart_cleaned GROUP BY Branch ORDER BY Branch;
SELECT payment_method, COUNT(*) AS Payment_Orders FROM walmart_cleaned GROUP BY payment_method;
SELECT City, COUNT(*) AS City_Purchases FROM walmart_cleaned GROUP BY City ORDER BY City_Purchases;

-- Prices
SELECT MAX(unit_price), MIN(unit_price) FROM walmart_cleaned;


-- Q1: Payment Method – Transactions & Quantity Sold
SELECT payment_method, COUNT(*) AS number_of_transactions, 
       SUM(quantity) AS quantity_sold 
FROM walmart_cleaned 
GROUP BY payment_method;

-- Q2: Highest-Rated Category per Branch
SELECT Branch, category, rk FROM (
    SELECT Branch, category, rating, 
           DENSE_RANK() OVER (PARTITION BY Branch ORDER BY rating DESC) AS rk
    FROM walmart_cleaned
) x WHERE rk = 1;

-- Q3: Busiest Day per Branch
SELECT Branch, weekday AS busiest_day, Transactions FROM (
    SELECT Branch, weekday, COUNT(*) AS Transactions,
           RANK() OVER (PARTITION BY Branch ORDER BY COUNT(*) DESC) AS rk
    FROM walmart_cleaned
    GROUP BY Branch, weekday
) x WHERE rk = 1;

-- Q4: Total Quantity of Items Sold per Payment Method
SELECT payment_method, SUM(quantity) AS items_sold 
FROM walmart_cleaned 
GROUP BY payment_method 
ORDER BY items_sold DESC;

-- Q5: Average, Min, Max Ratings per City
SELECT City, 
       ROUND(AVG(rating), 2) AS average_rating, 
       MIN(rating) AS min_rating, 
       MAX(rating) AS max_rating
FROM walmart_cleaned 
GROUP BY City;

-- Q6: Total Profit per Category
SELECT category, 
       ROUND(SUM(quantity * profit_margin), 2) AS total_profit
FROM walmart_cleaned 
GROUP BY category 
ORDER BY total_profit DESC;

-- Q7: Most Common Payment Method per Branch
SELECT Branch, payment_method FROM (
    SELECT Branch, payment_method, COUNT(*) AS cnt,
           RANK() OVER (PARTITION BY Branch ORDER BY COUNT(*) DESC) AS rk
    FROM walmart_cleaned 
    GROUP BY Branch, payment_method
) x WHERE rk = 1;

-- Q8: Categorize Sales into Morning, Afternoon, Evening Shifts
SELECT Branch,
       CASE 
           WHEN hour BETWEEN 6 AND 12 THEN 'Morning'
           WHEN hour BETWEEN 13 AND 17 THEN 'Afternoon'
           WHEN hour BETWEEN 18 AND 23 THEN 'Evening'
       END AS Shift,
       COUNT(*) AS total_sales
FROM walmart_cleaned
GROUP BY Branch, Shift
ORDER BY Branch, total_sales DESC;

-- Q9: Revenue Drop – Top 5 Branches with Highest Decline YoY
-- (Requires data for multiple years, else skip)
SELECT * FROM (
    SELECT curr.Branch, prev.revenue AS last_year_revenue, 
           curr.revenue AS current_year_revenue,
           ROUND((prev.revenue - curr.revenue) / prev.revenue, 2) AS decrease_ratio
    FROM (
        SELECT Branch, SUM(total_amount) AS revenue
        FROM walmart_cleaned
        WHERE YEAR(date) = 2023
        GROUP BY Branch
    ) curr
    JOIN (
        SELECT Branch, SUM(total_amount) AS revenue
        FROM walmart_cleaned
        WHERE YEAR(date) = 2022
        GROUP BY Branch
    ) prev
    ON curr.Branch = prev.Branch
) revenue_compare
ORDER BY decrease_ratio DESC
LIMIT 5;

-- Q10: Total Revenue by Shift of the Day
SELECT
       CASE 
           WHEN hour BETWEEN 6 AND 12 THEN 'Morning'
           WHEN hour BETWEEN 13 AND 17 THEN 'Afternoon'
           WHEN hour BETWEEN 18 AND 23 THEN 'Evening'
       END AS Shift,
       ROUND(SUM(total_amount), 2) AS total_revenue
FROM walmart_cleaned
GROUP BY Shift
ORDER BY total_revenue DESC;

-- Q11: Highest Profit Category per City
SELECT City, category, total_profit FROM (
    SELECT City, category, SUM(quantity * profit_margin) AS total_profit,
           RANK() OVER (PARTITION BY City ORDER BY SUM(quantity * profit_margin) DESC) AS rk
    FROM walmart_cleaned
    GROUP BY City, category
) x WHERE rk = 1;

-- Q12: Monthly Sales Trends per Branch
SELECT Branch, 
       DATE_FORMAT(date,'%M') AS Month,
       ROUND(SUM(total_amount), 2) AS monthly_revenue
FROM walmart_cleaned
GROUP BY Branch, Month
ORDER BY Branch ASC ,monthly_revenue DESC;

-- Q13: Top 3 Most Profitable Categories
SELECT category, ROUND(SUM(profit_margin * quantity), 2) AS total_profit
FROM walmart_cleaned
GROUP BY category
ORDER BY total_profit DESC
LIMIT 3;

-- Q14: Average Transaction Value per Branch
SELECT Branch, 
       ROUND(AVG(total_amount), 2) AS avg_transaction_value
FROM walmart_cleaned
GROUP BY Branch
ORDER BY avg_transaction_value DESC;

-- Q15: City with Highest Quantity Sold per Category
SELECT category, City, qty_sold FROM (
    SELECT City, category, SUM(quantity) AS qty_sold,
           RANK() OVER (PARTITION BY category ORDER BY SUM(quantity) DESC) AS rk
    FROM walmart_cleaned
    GROUP BY City, category
) x 
WHERE rk = 1;

-- Q16: Branches with Above-Average Sale per Transaction
SELECT Branch, 
       ROUND(AVG(total_amount), 2) AS avg_sale
FROM walmart_cleaned
GROUP BY Branch
HAVING avg_sale > (
    SELECT AVG(total_amount) FROM walmart_cleaned
);

-- Q17: Average Transaction Profit per Payment Method
SELECT payment_method, 
       ROUND(AVG(profit_margin * quantity), 2) AS avg_transaction_profit
FROM walmart_cleaned
GROUP BY payment_method
ORDER BY avg_transaction_profit DESC;

-- Q18: Peak Sales Hour per Branch
SELECT Branch, peak_hour, transactions FROM (
    SELECT Branch, hour AS peak_hour,
           COUNT(*) AS transactions,
           RANK() OVER (PARTITION BY Branch ORDER BY COUNT(*) DESC) AS rk
    FROM walmart_cleaned
    GROUP BY Branch, hour
) x WHERE rk = 1;

-- Q19: Category-wise Contribution to Total Revenue
SELECT category,
       ROUND(SUM(total_amount), 2) AS category_revenue,
       ROUND(SUM(total_amount) * 100 / (SELECT SUM(total_amount) FROM walmart_cleaned), 2) AS revenue_percentage
FROM walmart_cleaned
GROUP BY category
ORDER BY revenue_percentage DESC;

-- Q20: Most and Least Profitable Branches
SELECT Branch, profit FROM (
    SELECT Branch, ROUND(SUM(quantity * profit_margin), 2) AS profit,
           RANK() OVER (ORDER BY SUM(quantity * profit_margin) ASC) AS asc_rank,
           RANK() OVER (ORDER BY SUM(quantity * profit_margin) DESC) AS desc_rank
    FROM walmart_cleaned 
    GROUP BY Branch
) x 
WHERE asc_rank = 1 OR desc_rank = 1;

-- Q21: Hour-wise average transaction
SELECT hour, ROUND(AVG(total_amount), 2) AS Avg_Sale
FROM walmart_cleaned
GROUP BY hour ORDER BY hour;

-- Q22: Category with highest avg rating per payment method
SELECT payment_method, category, avg_rating FROM (
    SELECT payment_method, category, AVG(rating) AS avg_rating,
           RANK() OVER (PARTITION BY payment_method ORDER BY AVG(rating) DESC) AS rk
    FROM walmart_cleaned GROUP BY payment_method, category
) x WHERE rk = 1;

-- Q23: City buying most in each shift
SELECT Shift, City, Orders FROM (
    SELECT 
        CASE 
            WHEN hour BETWEEN 6 AND 12 THEN 'Morning'
            WHEN hour BETWEEN 13 AND 17 THEN 'Afternoon'
            WHEN hour BETWEEN 18 AND 23 THEN 'Evening'
        END AS Shift,
        City, COUNT(*) AS Orders,
        RANK() OVER (PARTITION BY 
            CASE 
                WHEN hour BETWEEN 6 AND 12 THEN 'Morning'
                WHEN hour BETWEEN 13 AND 17 THEN 'Afternoon'
                WHEN hour BETWEEN 18 AND 23 THEN 'Evening'
            END ORDER BY COUNT(*) DESC) AS rk
    FROM walmart_cleaned GROUP BY Shift, City
) x WHERE rk = 1;

-- Q24: Average quantity sold per weekday
SELECT weekday, ROUND(AVG(quantity), 2) AS Avg_Qty
FROM walmart_cleaned GROUP BY weekday ORDER BY Avg_Qty DESC;

-- Q25: Rating level distribution
SELECT rating_level, COUNT(*) AS Transactions
FROM walmart_cleaned GROUP BY rating_level ORDER BY Transactions DESC;

-- Q26: Profit contribution by city
SELECT City,
       ROUND(SUM(quantity * profit_margin), 2) AS City_Profit,
       ROUND(SUM(quantity * profit_margin)*100 / (SELECT SUM(quantity * profit_margin) FROM walmart_cleaned), 2) AS Profit_Share_Percentage
FROM walmart_cleaned GROUP BY City ORDER BY Profit_Share_Percentage DESC;

-- Q27: Most used payment method per city
SELECT City, payment_method FROM (
    SELECT City, payment_method, COUNT(*) AS cnt,
           RANK() OVER (PARTITION BY City ORDER BY COUNT(*) DESC) AS rk
    FROM walmart_cleaned GROUP BY City, payment_method
) x WHERE rk = 1;

-- Q28: Most frequent quantity sold
SELECT quantity, COUNT(*) AS Count
FROM walmart_cleaned GROUP BY quantity ORDER BY Count DESC LIMIT 5;

-- Q29: Monthly revenue by category
SELECT month, category, ROUND(SUM(total_amount), 2) AS Revenue
FROM walmart_cleaned GROUP BY month, category ORDER BY month, Revenue DESC;

-- Q30: Hour with lowest avg rating per category
SELECT category, hour, avg_rating FROM (
    SELECT category, hour, ROUND(AVG(rating), 2) AS avg_rating,
           RANK() OVER (PARTITION BY category ORDER BY AVG(rating)) AS rk
    FROM walmart_cleaned GROUP BY category, hour
) x WHERE rk = 1;
