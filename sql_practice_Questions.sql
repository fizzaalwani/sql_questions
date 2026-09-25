#Q1. Find total customers per country.
select country,count(customerNumber) as no_of_customers from customers group by country

#Q2. Countries having more than 5 customers.
select country,count(customerNumber) as no_of_customers from customers group by country
having count(customerNumber)>5

#Q3. Total payments by customer
select customerNumber,sum(amount) as total_payment from payments group by customerNumber

#Q4. Top 10 customers by payments.
select customerNumber,sum(amount) as total_payment from payments group by customerNumber
order by total_payment desc limit 10


#Q5. Average credit limit by country.
select country ,round(avg(creditLimit),2) as avg_limt from customers group by country


#Q6. Customers above average credit limit.
#1
EXPLAIN ANALYZE
select * from customers where creditLimit > (select avg(creditLimit) from customers)
#2
with avg_credit as (
select avg(creditLimit) as avg_credit_limit from customers 
)
select * from customers where creditLimit > ( select avg_credit_limit from avg_credit)

#Q7. Most expensive product.
select * from products order by MSRP desc limit 1

#Q8. Products above average MSRP.
select * from products where MSRP > (select avg(MSRP) from products)

#Q9. Count products per productLine.
select productLine,count(productCode) as no_of_products from products group by productLine

select * from products
#Q10. Average stock per productLine.
select productLine,round(avg(quantityInStock),2) as avg_stock from products group by productLine

select productLine,avg(quantityInStock) over(partition by productLine) from products


#Q11. Customer with highest payment
SELECT * FROM payments ORDER BY amount DESC LIMIT 1;

select customerNumber,sum(amount) as payment from payments group by customerNumber
order by payment desc limit 1

#Q12. Customers who never paid.
select c.* from customers c left join payments p on c.customerNumber=p.customerNumber 
where p.customerNumber is null



#Q13. Products never ordered.
select p.* from products p left join orderdetails od on p.productCode=od.productCode 
where od.productCode is null

#Q14. Employee and office city
select e.employeeNumber , o.city from employees e inner join offices o 
on e.officeCode=o.officeCode 

#Q15. Customer with sales rep.
 SELECT c.customerName,e.firstName FROM customers c JOIN employees e ON
c.salesRepEmployeeNumber=e.employeeNumber;

#Q16. Orders containing more than 5 products.
select orderNumber,count(productCode) as no_of_products from orderdetails group by orderNumber
having count(productCode) > 5

#Q17. Revenue per order
select orderNumber,sum(quantityOrdered * priceEach) as revenue from orderdetails
group by orderNumber


#Q18. Second highest payment.
select * from payments order by amount desc limit 1  offset 1

select customerNumber,sum(amount) as total_payment from payments group by customerNumber limit 1
offset 1

#Q19. Top 3 customers by revenue.
with cte as (
select customerNumber,SUM(amount)  as revenue from payments group by customerNumber
),ranking as (
select *,DENSE_RANK() OVER( order by revenue desc) as rnk from cte 
) 
select * from ranking where rnk<=3

select * from (
select customerNumber,sum(amount) as total_payment, dense_rank() over(order by sum(amount) desc) as rnk
from payments group by customerNumber )tb where tb.rnk < 4

#Q20. Highest stock product per productLine
with ranking as (
select *,ROW_NUMBER() OVER(PARTITION BY productLine order by quantityInStock desc)
as rnk from products
)
select * from ranking where rnk=1

select * from (
select *,ROW_NUMBER() over(partition by productLine order by quantityInStock desc) as rnk
 from products
 )tb where tb.rnk = 1

#Q21. Rank customers by payment.
select customerNumber,sum(amount) as revenue, RANK() OVER (order by sum(amount) desc) as rnk
from payments group by customerNumber

#Q22. Dense rank customers by payment.
select customerNumber,sum(amount) as revenue, DENSE_RANK() OVER (order by sum(amount) desc) as rnk
from payments group by customerNumber

#Q23. Row number products within productLine
select *,ROW_NUMBER() OVER(PARTITION BY productLine order by quantityInStock desc)
as rnk from products


#Q24. Running revenue by payment date
select *,sum(amount) over(order by paymentDate) as running_revenue 
from payments


#Q25. Running revenue by customer.
select *,sum(amount) over(partition by customerNumber order by paymentDate) as running_revenue
from payments


#Q26. 3-payment rolling average.
select *, AVG(amount) OVER(order by paymentDate rows between 2 preceding and current row)
as rolling_avg from payments

#Q27. Previous payment
select *,LAG(amount) over(order by paymentDate) as prev_payment from payments

#Q28. Next payment.
select *,LEAD(amount) over(order by paymentDate) as next_payment from payments

#Q29. Payment growth from previous.
select *,LAG(amount) over(order by paymentDate) as prev_payment, 
(amount - LAG(amount) over(order by paymentDate))
as growth from payments

#Q30. Latest payment per customer.
with rnk as (
select *,ROW_NUMBER() OVER(partition by customerNumber order by paymentDate desc) as rnk
from payments )
select * from rnk where rnk=1

#Q31. First payment per customer.
select *, FIRST_VALUE(amount) over(partition by customerNumber order by paymentDate) 
as first_payment from payments

#Q32. Customer quartiles.

#Q33. Revenue by country.
select c.country,sum(p.amount) as revenue from payments p inner join customers c 
on p.customerNumber=c.customerNumber group by c.country

#Q34. Revenue by employee.
select c.salesRepEmployeeNumber as employeeNumber,sum(p.amount) as revenue from payments p inner join customers c 
on p.customerNumber=c.customerNumber group by c.salesRepEmployeeNumber

#Q35. Best sales representative.
select c.salesRepEmployeeNumber as employeeNumber,sum(p.amount) as revenue from payments p inner join customers c 
on p.customerNumber=c.customerNumber group by c.salesRepEmployeeNumber order by revenue desc limit 1

#Q36. Revenue by office.

#Q37. Duplicate customer names.
select customerName,count(*) as duplicates from customers group by customerName
having count(*) >1

#Q38. Count distinct orders.
select count(distinct orderNumber) from orderdetails

#Q39. Customers contributing >5% revenue.
with revenue as (
select sum(amount) as total_revenue from payments
)
select customerNumber,sum(amount) as revenue from payments group by customerNumber
having sum(amount) > (select * from revenue) *0.05

#Q40. Country contribution percentage.
with revenue as (
select sum(amount) as total_revenue from payments
), revenue_per_country as (
select c.country,sum(p.amount) as revenue from payments p inner join customers c 
on p.customerNumber=c.customerNumber group by c.country
)
select *, round(revenue /(select * from revenue),2) as contribution_percentage
 from revenue_per_country

#Q41. Top 2 products in each productLine.
with rnk as (
select *,ROW_NUMBER() OVER(partition by productLine) as rnk from products
) select * from rnk where rnk<=2

#Q42. Stock above productLine average.
with avg_stock as (
select *,AVG(quantityInStock) OVER(PARTITION BY productLine ) as avg_stock from products
)
select * from avg_stock where quantityInStock > avg_stock

#Q43. Payment difference from next payment.
select *,LEAD(amount) over(order by paymentDate) as NEXT_payment, 
( LEAD(amount) over(order by paymentDate) - amount)
as payment_difference from payments

#Q44. Find orphan customers without sales rep
select * from customers where salesRepEmployeeNumber is null

#Q45. Revenue leaderboard.

#Q46. Monthly revenue.
SELECT year(paymentDate) as year,month(paymentDate) as month,
sum(amount) as revenue from payments
group by month(paymentDate),year(paymentDate)
order by year,month asc

#Q47. Daily revenue.
SELECT paymentDate,
sum(amount) as revenue from payments
group by paymentDate

#Q48. Customer lifetime value.
SELECT customerNumber,
sum(amount) as revenue from payments
group by customerNumber

#Q49. Most valuable customer in each country.
#1
with revenue_per_cust as (
select o.customerNumber,sum(od.quantityOrdered * od.priceEach) as revenue from orderdetails od
inner join orders o on od.orderNumber=o.orderNumber
group by o.customerNumber
), ranking as (
select r.*,c.country, DENSE_RANK() OVER(partition by c.country order by revenue desc) as rnk
 from revenue_per_cust r inner join customers c 
on c.customerNumber=r.customerNumber
)
select * from ranking where rnk=1

#2
SELECT *
FROM
(
    SELECT
        c.customerNumber,
        c.customerName,
        c.country,
        SUM(od.quantityOrdered * od.priceEach) AS revenue,
        DENSE_RANK() OVER(
            PARTITION BY c.country
            ORDER BY SUM(od.quantityOrdered * od.priceEach) DESC
        ) AS rnk
    FROM customers c
    JOIN orders o
        ON c.customerNumber = o.customerNumber
    JOIN orderdetails od
        ON od.orderNumber = o.orderNumber
    GROUP BY
        c.customerNumber,
        c.customerName,
        c.country
) t
WHERE rnk = 1;

#Q50. Inventory value by product.

#Q51. ProductLine inventory value.
select *,SUM(quantityInStock * MSRP) OVER(partition by productLine ) as inventory_value
from products

#Q52. Top inventory productLine
select productLine,SUM(quantityInStock * MSRP) as inventory_value
from products group by productLine order by inventory_value desc limit 1

#Q53. Customers with increasing payments.
select * from (
select *,LAG(amount) OVER(partition by customerNumber order by paymentDate asc) as prev_amount,
amount - LAG(amount) OVER(partition by customerNumber order by paymentDate asc) as growth
 from payments)tb where growth >0

#Q54. Customers whose latest payment exceeds previous.
select * from (
select *,LAG(amount) OVER(partition by customerNumber order by paymentDate asc) as prev_amount,
amount - LAG(amount) OVER(partition by customerNumber order by paymentDate asc) as growth
 from payments)tb where growth >0

#Q55. Revenue cumulative percentage.
with total_revenue as (
select sum(amount) from payments
)
select *,SUM(amount) OVER(order by paymentDate) as running_total,
(SUM(amount) OVER(order by paymentDate)/(select * from total_revenue))* 100  from payments

#Q56. Pareto 80/20 customers.
with total_revenue as (
select sum(amount) from payments
), running_total as (
select *,SUM(amount) OVER(order by amount desc) as running_total,
(SUM(amount) OVER(order by amount desc)/(select * from total_revenue))* 100  as cumulative_percentage
 from payments
 )
 select * from running_total where cumulative_percentage<=80 

#Q57. Employee hierarchy.

#Q58. Find gaps in ranking.

#Q59. Count orders per customer without double counting.
select count(distinct orderNumber) from orderdetails

#Q60. Build country KPI report.
select c.country ,
count(distinct c.customerNumber) as no_of_customers,
count(distinct o.orderNumber) as no_of_orders,
floor(count(distinct o.orderNumber) / count(distinct c.customerNumber))  as avg_order_per_customer,
sum(quantityOrdered * priceEach) as revenue,
round(avg(quantityOrdered * priceEach),2) as avg_revenue
from customers c
inner join orders o on o.customerNumber=c.customerNumber
inner join orderdetails od on o.orderNumber=od.orderNumber
group by c.country


select * from orderdetails
#Q61. customers who have not ordered formore than 90 days
with recent_order as (
select customerNumber,max(paymentDate) as latest_order_date from payments 
group by customerNumber
) 
select *,DATEDIFF(curdate() , latest_order_date) from recent_order
where DATEDIFF(curdate() , latest_order_date) > 90

#62. Rank customers by payments
select customerNumber,sum(amount), DENSE_RANK() OVER( order by sum(amount) desc) as rnk 
from payments group by customerNumber

#Q63. Find duplicate customers
select customerNumber,count(*) as duplicates from customers group by customerNumber
having count(*) > 1

#Q64. Second highest payment
with ranked_payments as (
  select sum(amount) as payment, DENSE_RANK() OVER (order by sum(amount) desc) as rnk from payments 
  group by customerNumber
)
select * from ranked_payments where rnk=2

#Q65. Running revenue by date.
select *,sum(amount) over(order by paymentDate asc) as running_revenue from payments

#Q66. Rolling Total
select *,sum(amount) over(order by paymentDate rows between 2 preceding and current row
 ) as rolling_total from payments
 
#Q67. Moving Average
select *,avg(amount) over(order by paymentDate rows between 2 preceding and current row
 ) as moving_avg from payments
 
 #Q68. what 2 products are brought together frequently
--  select * from orderdetails

 select od.productCode,odd.productCode,count(*) as no_of_times_bought_togther from orderdetails od inner join orderdetails odd
 on od.orderNumber=odd.orderNumber
 AND od.productCode < odd.productCode
--  where od.productCode != odd.productCode
 group by od.productCode,odd.productCode
 order by count(*) desc

#hard 
 #Find second highest payment per customer.
 select * from (
 select *,RANK() OVER(PARTITION BY customerNumber order by amount desc) as rnk from payments
 )tb where rnk=2
 
#Find top-selling product in each productLine.
with rnk as (
select p.productLine,p.productCode,DENSE_RANK() OVER (partition by p.productLine order by sales desc)
as rnk from 
(
select productCode ,sum(quantityOrdered) as sales from orderdetails 
group by productCode
)tb
inner join products p on p.productCode=tb.productCode
) select * from rnk where rnk=1
/*Hard

Find employees managing customers with the highest total revenue.
*/


#Q2Find customers who placed their first order this month.
select * from orders where month(orderDate)= month(curdate()) and 
year(orderDate)=year(curdate())

#Q3. Find customers who made exactly one purchase.
select customerNumber,count(orderNumber) from orders 
group by customerNumber
having count(orderNumber)=1


#Customer Analytics
#Q4. Find customers who haven't ordered in the last 30 days.
select customerNumber,datediff(curdate(),orderDate) from orders 
where datediff(curdate(),orderDate) > 30

#Q5. Find repeat customers.
select customerNumber,count(distinct orderNumber) as no_of_orders from orders group by customerNumber
having count(distinct orderNumber) > 1

#Q6. Find customers who increased their spending every month.
select * from orders

#Q7. Find the top 10 customers contributing most revenue.
select o.customerNumber,sum(quantityOrdered * priceEach) as revenue from orderdetails od
inner join orders o on od.orderNumber = o.orderNumber 
group by o.customerNumber order by revenue desc limit 10


#Q8. Find customers placing multiple orders on the same day.
select customerNumber, date(orderDate),count(orderNumber) from orders 
group by customerNumber, date(orderDate) having count(orderNumber) > 1

#Q9Find the second highest order for every customer.
with cte as(
select o.customerNumber,o.orderNumber,sum(od.quantityOrdered * od.priceEach) as revenue from orderdetails od
inner join orders o on od.orderNumber = o.orderNumber
 group by o.orderNumber, o.customerNumber
 )  , ranked as ( 
 select *,RANK() OVER(partition by customerNumber order by revenue desc) as rnk from cte
 )
 select * from ranked where rnk=2

#Q10. Find customers who purchased in three consecutive months.
WITH cte AS (
    SELECT DISTINCT 
        customerNumber,
        DATE_FORMAT(orderDate, '%Y-%m-01') AS order_month
    FROM orders
),

cte_2 AS (
    SELECT *,
        LAG(order_month) OVER (
            PARTITION BY customerNumber
            ORDER BY order_month
        ) AS prev_date
    FROM cte
),

cte_3 AS (
    SELECT *,
        TIMESTAMPDIFF(MONTH, prev_date, order_month) AS current_mdiff
    FROM cte_2
),

cte_4 AS (
    SELECT *,
        LAG(current_mdiff) OVER (
            PARTITION BY customerNumber
            ORDER BY order_month
        ) AS prev_mdiff
    FROM cte_3
)

SELECT DISTINCT customerNumber
FROM cte_4
WHERE current_mdiff = 1
  AND prev_mdiff = 1;

select timestampdiff(MONTH, curdate(),'2026-11-06')

select month(curdate())
#Q11. Running revenue.
select *,sum(quantityOrdered*priceEach) over(order by orderNumber,quantityOrdered) as running_revenue
 from orderdetails

#Q12. Find cancelled orders.
select * from orders where status='Cancelled'

#Q11. Find the average time between two consecutive orders.
with cte as (
select orderNumber,orderDate,LAG(orderDate) over(order by orderDate) as previous_orderDate  from orders
) , time_bw_orders as (
select *,datediff(orderDate,previous_orderDate) as time_bw from cte where previous_orderDate is not null
) select avg(time_bw) as avg_time from time_bw_orders

-- Q12. For each customer, find their longest period of inactivity between two consecutive orders. 
-- Then return only customers whose longest inactivity period is greater than the overall average 
-- inactivity period across all customers.
with cte as (
select customerNumber,orderDate,LAG(orderDate) over(partition by customerNumber order by orderDate) 
as previous_order_date
from orders
) , diff as 
(
select *,datediff(orderDate, previous_order_date) as time_diff from cte where previous_order_date 
is not null )
,
avg_overall_cte as 
(
select avg(time_diff) as avg_overall from diff
)
select customerNumber,max(time_diff) from diff group by customerNumber having max(time_diff) > 
(select avg_overall from avg_overall_cte)

#Q13. Lowest revenue customer in each country.
with cte as (
select o.customerNumber, sum(od.quantityOrdered * od.priceEach) as revenue from orderdetails od 
inner join orders o on od.orderNumber=o.orderNumber
group by o.customerNumber
),cte_2 as 
( 
select ct.*,c.country from cte ct inner join customers c on ct.customerNumber = c.customerNumber 
),
cte_3 as (
select *,min(revenue) over(partition by country) as min_revenue from cte_2
)
select * from cte_3 where revenue = min_revenue

-- Output: 6

-- Raw Table
--     ↓
-- FROM
--     ↓
-- WHERE
--     ↓
-- GROUP BY
--     ↓
-- Aggregates (SUM, COUNT, AVG)
--     ↓
-- HAVING
--     ↓
-- Window Functions (RANK, ROW_NUMBER, LAG, LEAD, FIRST_VALUE...)
--     ↓
-- SELECT
--     ↓
-- ORDER BY
--     ↓
-- LIMIT

select curdate()
select datediff(curdate(),"2026-07-10")
/*
Real-life SQL Interview Questions (Data Engineering)

These are much closer to what companies like Dun & Bradstreet, Contour, Systems Ltd., Careem, Bazaar, Afiniti, Motive, etc. ask.

Interview Q1 — Medium

Find customers whose total revenue decreased compared with the previous year.

Interview Q2 — Medium

Find the top 3 customers by revenue in each country.

Ties should be included.

Interview Q3 — Medium-Hard

Find customers whose latest order value is greater than their average order value across all previous orders.

Interview Q4 — Hard

Find the longest consecutive monthly purchasing streak for each customer.

Example:





6

Find customers whose revenue dropped by more than 50%.



8

Find customers who purchased in three consecutive months.

9

Find customers who ordered but never paid.

10

Find inactive customers.

Order Analytics
11

Find the average time between two consecutive orders.

13

Find orders with more than five products.

14

Find cancelled orders.

15

Find orders containing products from multiple categories.

16

Find orders whose value exceeds the customer's average order value.

17

Find the largest order for every customer.


19

Find duplicate orders.

20

Find orders that have never been shipped.

Revenue Analytics
21

Monthly revenue trend.

22

Year-over-year revenue growth.

23

Running revenue.

24

Revenue contribution of each customer.


26

Top-selling products.

27

Products generating less than 5% revenue.

28

Revenue by country.

29

Highest revenue month.

30

Average order value.

Ranking
31

Top 3 customers per country.

32

Top-selling product in every category.

33

Highest-paid employee per office.


35

Nth highest salary.

36

Ranking with ties.

37

Detect ranking gaps.

38

Percentile ranking.

39

Quartile analysis using NTILE().

40

Median salary.

Window Functions
41

Running total.

42

Moving average.

43

Compare current order with previous order.

44

Growth percentage.

45

Rolling 7-day revenue.

46

Longest increasing sales streak.

47

Longest inactivity streak.

48

First purchase per customer.

49

Last purchase per customer.

50

Difference between consecutive purchases.

Data Engineering Scenarios
51

Detect duplicate records.

52

Find orphan records.

53

Validate foreign keys.

54

Customers without orders.

55

Orders without customers.

56

Products never sold.

57

Employees without managers.

58

Build a country KPI dashboard.

59

Daily ETL validation report.

60

Generate a monthly business report.*/

/*
Raw Table
    ↓
FROM
    ↓
WHERE
    ↓
GROUP BY
    ↓
Aggregates (SUM, COUNT, AVG)
    ↓
HAVING
    ↓
Window Functions (RANK, ROW_NUMBER, LAG, LEAD, FIRST_VALUE...)
    ↓
SELECT
    ↓
ORDER BY
    ↓
LIMIT
*/


#Q59. Count orders per customer without double counting.
select count(distinct orderNumber) from orderdetails

#Q60. Build country KPI report



#DDL AND DML
/*
DDL (Data Definition Language)

DDL changes the structure of the database.

Commands:
CREATE
ALTER
DROP
TRUNCATE
RENAME
*/

CREATE DATABASE company_db;

USE company_db

CREATE TABLE employees
(
emp_id INT PRIMARY KEY,
emp_name VARCHAR(100),
department VARCHAR(66),
salary DECIMAL(10,2),
joining_date DATE
)

ALTER TABLE employees
ADD email VARCHAR(50)

ALTER TABLE employees
MODIFY salary DECIMAL(12,2)

ALTER TABLE employees
RENAME COLUMN emp_name to employee_name

ALTER TABLE employees
DROP COLUMN email

#delete all rows
TRUNCATE TABLE employees

DROP TABLE employees;

RENAME TABLE employees TO employee_data;

RENAME TABLE employee_data to employees ;

INSERT INTO employees
VALUES
(
1,
'Ali',
'IT',
80000,
'2024-01-10'
);

INSERT INTO employees
VALUES
(2,'Sara','HR',70000,'2023-06-12'),
(3,'Ahmed','Finance',90000,'2022-05-11'),
(4,'Fatima','IT',85000,'2021-08-19');

INSERT INTO employees
(emp_id, emp_name)
VALUES
(5,'Hamza');


UPDATE employees
SET salary = salary + 5000
WHERE department='IT';

UPDATE employees
SET department='Data',
salary=95000
WHERE emp_id=2;

DELETE
FROM employees
WHERE emp_id=3;

DELETE FROM employees;

/*
Q1

Create a table named departments with:

department_id
department_name
manager_name
Q2

Add a column called location.

Q3

Change manager_name to 200 characters.

Q4

Rename location to office_location.

Q5

Drop office_location.

Q6

Insert five employees.

Q7

Increase all HR salaries by 10%.

Q8

Delete employees earning less than 40,000.

Q9

Remove all records but keep the table.

Q10

Delete the table completely.
*/

select * from customers c left join orders o on c.customerNumber=o.customerNumber
where o.orderDate is null

with cte as (
select *, CASE when buyPrice> 100 THEN "High Price" ELSE "Avg Price" END as price_status from products
)

select price_status,count(productCode) as no_of_products from cte group by price_status

#find running total of each customer on their orders
with cte as (
select o.customerNumber, od.orderNumber, sum(od.quantityOrdered * od.priceEach) as revenue from orderdetails od
inner join orders o on od.orderNumber=o.orderNumber
group by od.orderNumber,o.customerNumber 
)

select *,SUM(revenue) OVER(partition by customerNumber order by revenue ) as running_total from cte


select * from orders
#highest stock product in each productLine
with cte as(
select *, DENSE_RANK() OVER(partition by productLine order by quantityInStock desc) as rnk from products
)
select * from cte where rnk=1


#find duplicate customers
with cte as (
select *, COUNT(*) over(partition by customerName) as rnk from customers
)
select * from cte where rnk>1

#Rank customers by total revenue.
with cte as (
select o.customerNumber, sum(od.quantityOrdered * od.priceEach) as revenue from orderdetails od
inner join orders o on od.orderNumber=o.orderNumber
group by o.customerNumber 
)select * , DENSE_RANK() OVER(order by revenue desc) as rnk from cte

#Find each customer's previous order amount.
with cte as (
select o.customerNumber,o.orderNumber,o.orderDate, (od.quantityOrdered * od.priceEach) as revenue from orderdetails od
inner join orders o on od.orderNumber=o.orderNumber
) select *,LAG(revenue) OVER(partition by customerNumber order by orderDate) as prev_order_Amount,
revenue - LAG(revenue) OVER(partition by customerNumber order by orderDate) as order_diff from cte

#monthly revenue
with cte as (
select year(orderDate) as year,month(orderDate) as month, sum(od.quantityOrdered*priceEach) as revenue from orderdetails od inner join 
orders o on o.orderNumber=od.orderNumber group by month(orderDate), year(orderDate)
)
select *, LAG(revenue) OVER(order by year ,month) as prev_revenue ,
 (revenue -LAG(revenue) OVER(order by year ,month))/revenue *100 
as growth from cte



#monthly running revenue
with cte as (
select o.customerNumber,od.orderNumber,orderDate,date_format(o.orderDate,'%Y-%m') as orderDate_Formatted,(od.quantityOrdered * od.priceEach) as revenue from orderdetails od 
inner join orders o on o.orderNumber=od.orderNumber
)
select *, sum(revenue) over(partition by orderDate_Formatted order by revenue) as monthly_running_revenue 
from cte