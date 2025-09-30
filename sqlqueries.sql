SELECT * FROM coffee_shop_sales

UPDATE coffee_shop_sales
SET transaction_date=STR_TO_DATE(transaction_date, '%d-%m-%Y');

ALTER TABLE coffee_shop_sales
MODIFY COLUMN transaction_date DATE;

DESCRIBE coffee_shop_sales

UPDATE coffee_shop_sales
SET transaction_time=STR_TO_DATE(transaction_time, '%H:%i:%s');

ALTER TABLE coffee_shop_sales
MODIFY COLUMN transaction_time TIME;

DESCRIBE coffee_shop_sales

SELECT * FROM coffee_shop_sales

ALTER TABLE coffee_shop_sales
CHANGE COLUMN ï»¿transaction_id transaction_id INT

--total sales analysis
--EACH month
SELECT ROUND(SUM(unit_price* transaction_qty)) as Total_sales
FROM coffee_shop_sales
WHERE 
MONTH(transaction_date)=5 --may month

--slected month and prev month
SELECT 
    MONTH(transaction_date) AS month, 
    ROUND(SUM(unit_price*transaction_qty)) AS total_sales,
    (SUM(unit_price*transaction_qty)-LAG(SUM(unit_price*transaction_qty),1)
    OVER(ORDER BY MONTH(transaction_date)))/LAG(SUM(unit_price*transaction_qty),1)
    OVER(ORDER BY MONTH(transaction_date))*100 AS mom_increase_percentage
FROM coffee_shop_sales
WHERE MONTH(transaction_date) IN (4,5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date )

--Oderanalysis

SELECT COUNT(transaction_id) AS Total_orders
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5

SELECT 
    MONTH(transaction_date) AS month, 
    ROUND(COUNT(transaction_id)) AS total_orders,
    (COUNT(transaction_id)-LAG(COUNT(transaction_id),1)
    OVER(ORDER BY MONTH(transaction_date)))/LAG(COUNT(unit_price*transaction_id),1)
    OVER(ORDER BY MONTH(transaction_date))*100 AS mom_increase_percentage
FROM coffee_shop_sales
WHERE MONTH(transaction_date) IN (4,5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date);

--total qty sold
SELECT SUM(transaction_qty) AS Total_quantity_sold
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=6

SELECT 
    MONTH(transaction_date) AS month, 
    ROUND(SUM(transaction_qty)) AS total_quantity_sold,
    (SUM(transaction_qty)-LAG(SUM(transaction_qty),1)
    OVER(ORDER BY MONTH(transaction_date)))/LAG(SUM(transaction_qty),1)
    OVER(ORDER BY MONTH(transaction_date))*100 AS mom_increase_percentage
FROM coffee_shop_sales
WHERE MONTH(transaction_date) IN (4,5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date )

SELECT 
    CONCAT(ROUND(SUM(unit_price*transaction_qty)/1000,1), 'K') AS Total_Sales,
    CONCAT(ROUND(SUM(transaction_qty)/1000,1),'K') AS Total_qty_sold,
    CONCAT(ROUND(COUNT(transaction_id)/1000,1),'K') AS total_orders
FROM coffee_shop_sales
WHERE transaction_date='2023-05-18'

--sales analysis according to weekdays and week ends

SELECT
CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'Weekends'
ELSE 'Weekdays'
END AS day_type,
CONCAT(ROUND(SUM(unit_price*transaction_qty)/1000,1),'K') as total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5
GROUP BY
    CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'weekends'
    ELSE 'Weekdays'
    END
    
--sales analysis by store location

SELECT 
    store_location,
    CONCAT(ROUND(SUM(unit_price*transaction_qty)/1000,1),'K') AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5
GROUP BY store_location
ORDER BY SUM(unit_price*transaction_qty) DESC

--daily sales analysis by avg line 

SELECT CONCAT(ROUND(AVG(total_sales)/1000,1),'K') AS avg_sales
FROM
   (
   SELECT SUM(unit_price*transaction_qty) as total_sales
   FROM coffee_shop_sales
   WHERE MONTH(transaction_date)=5
   GROUP BY transaction_date
   ) AS inner_query
   
SELECT DAY(transaction_date) AS day_of_month,
	   SUM(unit_price*transaction_qty) AS total_Sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5
GROUP BY DAY(transaction_date)
ORDER BY DAY(transaction_date)

SELECT 
    day_of_month,
    CASE 
       WHEN total_sales>avg_sales THEN 'Above average'
       WHEN total_sales<avg_sales THEN 'Below average'
       ELSE 'average'
	END AS sales_status,
    total_sales
FROM(
    SELECT 
         DAY(transaction_date) AS day_of_month,
         SUM(unit_price*transaction_qty) AS total_sales,
         AVG(SUM(unit_price*transaction_qty)) OVER() AS avg_sales
	FROM coffee_shop_sales
    WHERE MONTH(transaction_date)=5
    GROUP BY DAY(transaction_date)
    ) AS sales_data
ORDER BY day_of_month
         
--sales by product category

SELECT 
    product_category,
    SUM(unit_price*transaction_qty) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5
GROUP BY product_category
ORDER BY SUM(unit_price*transaction_qty) DESC

SELECT 
    product_type,
    SUM(unit_price*transaction_qty) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5
GROUP BY product_type
ORDER BY SUM(unit_price*transaction_qty) DESC
LIMIT 10

SELECT 
    SUM(unit_price*transaction_qty) AS total_sales,
    SUM(transaction_qty) as Total_qty_sold,
    COUNT(*) AS total_orders
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5
AND DAYOFWEEK(transaction_date)=2
AND HOUR(transaction_time) =8

SELECT 
    HOUR(transaction_time),
    SUM(unit_price*transaction_qty) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date)=5
GROUP BY HOUR(transaction_time)
ORDER BY HOUR(transaction_time)

SELECT 
    CASE 
        WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
        WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
        WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
        WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
        WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
        WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
        ELSE 'Sunday'
    END AS Day_of_Week,
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales
FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) = 5 -- Filter for May (month number 5)
GROUP BY 
    CASE 
       WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
        WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
        WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
        WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
        WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
        WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
        ELSE 'Sunday'
    END;

