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
select country,avg(creditLimit) as avg_credit_limit from customers group by country

#Q6. Customers above average credit limit.
#1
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

#Q10. Average stock per productLine.
select productLine,round(avg(quantityInStock),2) as avg_stock from products group by productLine

#Q11. Customer with highest payment
SELECT * FROM payments ORDER BY amount DESC LIMIT 1;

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

#Q19. Top 3 customers by revenue.
with cte as (
select customerNumber,SUM(amount)  as revenue from payments group by customerNumber
),ranking as (
select *,DENSE_RANK() OVER( order by revenue desc) as rnk from cte 
) 
select * from ranking where rnk<=3

#Q20. Highest stock product per productLine
with ranking as (
select *,ROW_NUMBER() OVER(PARTITION BY productLine order by quantityInStock desc)
as rnk from products
)
select * from ranking where rnk=1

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

#Q50. Inventory value by product.

#Q51. ProductLine inventory value.

#Q52. Top inventory productLine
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

