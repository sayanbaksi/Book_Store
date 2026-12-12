use data;
select * from book;
select * from orders;
select * from customers;

--Find all unique customers (ID, Name, and Email) who have purchased at least one book priced strictly above $45.

select DISTINCT c.name, c.Customer_ID, c.email from customers c
join orders o on c.Customer_ID = o.customer_ID
join book b on o.Book_ID = b.Book_ID
where b.Price> 45;

--Calculate the total orders, total units sold, and total revenue per book genre specifically for orders placed in 2024. Order by revenue highest to lowest.

SELECT b.Genre,
       COUNT(o.Order_ID) AS total_orders,
       SUM(o.Quantity) AS unit_sold,
       ROUND(SUM(o.Total_Amount), 2) AS revenue
FROM customers c
JOIN orders o ON c.Customer_ID = o.Customer_ID
JOIN book b ON o.Book_ID = b.Book_ID
WHERE o.Order_Date >= '2024-01-01' AND o.Order_Date < '2025-01-01'
GROUP BY b.Genre
ORDER BY revenue DESC;

--Which Country + Genre combinations have a total purchase volume of 15 or more books?

select c.Country, b.Genre , sum(o.Quantity) as total_book 
from customers c
join orders o 
on c.Customer_ID = o.Customer_ID
join book b
on b.Book_ID = o.Book_ID
group by c.Country, b.Genre
having sum(o.Quantity) >= 15
order by total_book desc;


--Identify books currently sitting in inventory that have never been ordered (0 orders). Show Book ID, Title, and current Stock.

select b.Book_ID, b.Title, b.Stock
from book b
join orders o 
on o.Book_ID = b.Book_ID
where o.Order_ID is Null;



--Find customers who have purchased books across 4 or more distinct genres. Display Customer ID, Name, and the count of distinct genres.

select c.name, count(distinct b.Genre) as  genre, c.Customer_ID
from customers c
join orders o  
on o.Customer_ID = c.Customer_ID
join book b
on b.Book_ID = o.Book_ID
group by c.Customer_ID, c.Name
having genre > 4
order by genre desc;



--Using a CTE and Window Function (RANK), find the #1 highest-spending customer within each book genre (include ties).
WITH CustomerGenreSpend AS (
    SELECT 
        b.Genre,
        c.name,
        ROUND(SUM(o.Total_Amount), 2) AS Genre_Spend,
        RANK() OVER (PARTITION BY b.Genre ORDER BY SUM(o.Total_Amount) DESC) AS rnk
    FROM customers c
    JOIN orders o ON c.Customer_ID = o.Customer_ID
    JOIN book b ON o.Book_ID = b.Book_ID
    GROUP BY b.Genre, c.Customer_ID, c.name
)
SELECT Genre, name, Genre_Spend
FROM CustomerGenreSpend
WHERE rnk = 1
ORDER BY Genre;