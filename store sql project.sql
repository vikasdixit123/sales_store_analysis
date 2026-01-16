create database store;

create table sales_store(
transaction_id varchar(15),
customer_id varchar(15),
customer_name varchar(30),
customer_age int,
gender varchar(15),
product_id varchar(15),
product_name varchar(15),
product_category varchar(15),
quantiy int,
prce float,
payment_mode varchar(15),
purchase_date date,
time_of_purchase time,
status varchar(15)
);
select * from store;
SELECT COUNT(*) FROM sales;
SHOW DATABASES;
use store;
SELECT DATABASE();

describe sales;
-- Data Cleaning
-- step 1:- To Check for Duplicates

SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY 
               transaction_id,
               customer_id,
               product_id,
               purchase_date,
               time_of_purchase
           ORDER BY transaction_id
       ) AS rn
FROM sales;
SET SQL_SAFE_UPDATES = 0;

DELETE t1
FROM sales t1
JOIN (
    SELECT 
        transaction_id,
        customer_id,
        product_id,
        purchase_date,
        time_of_purchase
    FROM sales
    GROUP BY 
        transaction_id,
        customer_id,
        product_id,
        purchase_date,
        time_of_purchase
    HAVING COUNT(*) > 1
) t2
ON t1.transaction_id = t2.transaction_id
AND t1.customer_id = t2.customer_id
AND t1.product_id = t2.product_id
AND t1.purchase_date = t2.purchase_date
AND t1.time_of_purchase = t2.time_of_purchase;

SET SQL_SAFE_UPDATES = 1;
SELECT 
    transaction_id,
    COUNT(*) 
FROM sales
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- checking Null values
          SELECT *
FROM sales
WHERE transaction_id IS NULL
or customer_id is null
or customer_name is null
or customer_age is null
or gender  is null
or product_id is null
or product_name is null
or product_category is null
or quantity is null
  or price is null
or payment_mode is null;
select * from sales;
-- Step 4:- Data cleaning
select distinct gender
from sales;
SET SQL_SAFE_UPDATES = 0;
update sales
set gender = 'M'
where gender = 'male';
update sales
set gender = 'F'
where gender = 'Female';

select distinct payment_mode
from sales;
update sales
set payment_mode = 'CC'
where payment_mode = 'credit card';

-- Data analysis--
-- Q1 what are the top 5 most selling products by quantity?
select * from sales;
select product_name , sum(quantity) as total_quantity_sold
from sales
where status = 'delivered'
group by product_name
order by total_quantity_sold desc
limit 5;
-- Busniess problem: we dont know which products are most in demand.
-- Busniess Impact: Help prioritize stock boost sales through targeted promotions.
-- Q2 which products are frequently canceled?
 SELECT 
    product_name,
    COUNT(*) AS cancelled_count
FROM sales
WHERE status = 'cancelled'
GROUP BY product_name
ORDER BY cancelled_count DESC;
 -- Busniess Problem :- Frequent cancellations affect revenue and customer trust.
-- Busniess Impact :- Identify poor performing products to improve quality or remove from catalog.
-- Q3 What time of the day has the highest number of purchase?
select * from sales;
select
case 
when hour(time_of_purchase) between 0 and 5 then 'Night'
when hour(time_of_purchase) between 6 and 11 then 'Morning'
when hour(time_of_purchase) between 12 and 17 then 'AfterNoon'
when hour(time_of_purchase) between 18 and 23 then 'Evening'
end as Time_of_day,
count(*) as total_orders
from sales
group by 
case 
when hour(time_of_purchase) between 0 and 5 then 'Night'
when hour(time_of_purchase) between 6 and 11 then 'Morning'
when hour(time_of_purchase) between 12 and 17 then 'AfterNoon'
when hour(time_of_purchase) between 18 and 23 then 'Evening'
end
order by Total_orders desc;
-- Business Problem :- Find Peak Sale Times.
-- Busniess Impact:- Optimize staffing, promotions, and server loads.
-- Q4 who are the top 5 highest spending customers?
select * from sales;
select Customer_name , concat('₹', format(sum(price*quantity),2)) as Total_spend
from sales
group by Customer_name
order by  Total_spend desc
Limit 5;
-- Busniess problem solve:- Identify VIP Cutsomers
-- Busniess Impact :- personalized offers, loyality reward. 
-- Q5 which product categories generate the highest revenue?
select * from sales;
SELECT 
    product_category,
    SUM(price * quantity) AS total_revenue
FROM sales
GROUP BY product_category
ORDER BY total_revenue DESC;
-- Busniess Problem Solved:- Identify Top- performing product Categories.
-- Busniess Impact :- Refine Product strategy ,supply chain and promotions. 
-- Q6 What is the return/cancellation rate per product category?--
select * from sales;
-- cancellation 
select product_name, 
concat(format(count(case when status = 'cancelled' then 1 end)*100/count(*), '2'), '%') as canclled_percent
from sales
group by product_name
order by canclled_percent desc;
-- return --
select product_name, 
concat(format(count(case when status = 'returned' then 1 end)*100/count(*), '2'), '%') as return_percent
from sales
group by product_name
order by return_percent desc;
-- Busniess Problem Solved:- monitor dissatisfaction per category
-- Busniess Impact:- Reduce returns,improve product descriptions/expectations.
-- Helps identify and fix product issues.
-- Q7 what is the most preferred payment mode?
select * from sales;
select payment_mode , count(*) as mode_count
from sales
group by payment_mode
order by mode_count desc;
-- Busniess Problem Solved:- Know which payment options customers prefer.alter-- 
-- Busniess Impact:- streamline processing, prioritize popular modes.
-- Q8 How does age group purchasing behavior?
select * from sales;
select 
case 
when customer_age between 18 and 25 then '18-25'
when customer_age between 26 and 35 then '26-35'
when customer_age between 36 and 50 then '36-50'else '50+'
end as customer_age,
concat(format(sum(price*quantity),'2'),' ₹') as Total_purchase 
from sales
group by case 
when customer_age between 18 and 25 then '18-25'
when customer_age between 26 and 35 then '26-35'
when customer_age between 36 and 50 then '36-50'else '50+'
end 
order by sum(price*quantity) desc;
-- Busniess Problem Solved:- Understand Customer demographics.
-- Busniess impact :- Targeted marketing and product recommendations bt age group.
-- Q9 Whats the monthly sales trend?
select * from sales;
SELECT
    DATE_FORMAT(
        STR_TO_DATE(purchase_date, '%Y-%m-%d'),
        '%Y-%m'
    ) AS month,
    SUM(price*quantity) AS total_sales
FROM sales
GROUP BY month
ORDER BY month;
-- Busniess Problem :- sales Fluctuations go unnoticed.
-- Busniess Impact:- Plan inventory and marketing according to seasonal trends.
-- Q10 Are certain genders buying more specific product categories?
select * from sales;
SELECT
    product_category,
    SUM(CASE WHEN gender = 'M' THEN 1 ELSE 0 END) AS M,
    SUM(CASE WHEN gender = 'F' THEN 1 ELSE 0 END) AS F
FROM sales
GROUP BY product_category
ORDER BY product_category;
-- Busniess Problem Solved:- Gender Based Product preferences.
-- Busniess Impact:- Personalized, geneder-focus campaigns.
