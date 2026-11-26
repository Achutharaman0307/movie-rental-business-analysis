use movie_rental2;

SELECT * FROM payment;

--- Q1: Which customers have spent above the average total payment amount? ---

SELECT c.customer_id, c.first_name, c.last_name, SUM(p.amount) AS total_spent
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(p.amount) >
(SELECT AVG(total_payment)
FROM
(SELECT customer_id, SUM(amount) AS total_payment 
FROM payment
GROUP BY customer_id) AS customer_total
)
ORDER BY total_spent DESC;

--- Q1 END ---

--- Q2: What are the top 10 most rented films, and how does each compare to the overall average rental count? ---

SELECT TOP 10 f.film_id, f.title,
( SELECT COUNT(*) FROM rental r
INNER JOIN inventory i ON r.inventory_id = i.inventory_id
WHERE i.film_id = f.film_id) AS rental_count,
( SELECT AVG(film_rentals * 1.0)
FROM
( SELECT i2.film_id, COUNT(r2.rental_id) AS film_rentals
FROM inventory i2
LEFT JOIN rental r2 ON i2.inventory_id = r2.inventory_id
GROUP BY i2.film_id) AS rental_average
) AS overall_average_rental_count
FROM film f
ORDER BY rental_count DESC;

--- Q2 END ---

--- Q3: Which films have never been rented? ---

SELECT f.film_id, f.title, f.rating, f.rental_rate
FROM film f
WHERE NOT EXISTS
( SELECT 1 FROM inventory i
INNER JOIN rental r ON i.inventory_id = r.inventory_id
WHERE i.film_id = f.film_id
)
ORDER BY f.rental_rate DESC;

--- Q3 END ---

--- Q4: Which customers rented more films than the average customer in their store? ---

SELECT c.customer_id, c.first_name, c.last_name, c.store_id, COUNT(r.rental_id) AS rental_count
FROM customer c
INNER JOIN rental r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.store_id
HAVING COUNT(r.rental_id) >
( SELECT AVG(customer_rental_count * 1.0) FROM
( SELECT c2.customer_id, c2.store_id, COUNT(r2.rental_id) AS customer_rental_count
FROM customer c2
JOIN rental r2 ON c2.customer_id = r2.customer_id
GROUP BY c2.customer_id, c2.store_id
) AS store_customer_rentals
WHERE store_customer_rentals.store_id = c.store_id
) ORDER BY rental_count DESC;

--- Q4 END ---

--- Q5: What is the revenue contribution of each film category compared to total store revenue? ---

SELECT category, SUM(category_revenue) AS category_revenue,
( SELECT SUM(category_revenue) FROM
( SELECT cat.name AS category, SUM(p.amount) AS category_revenue
FROM category cat
JOIN film_category fc ON cat.category_id = fc.category_id
JOIN inventory i ON fc.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN payment p ON r.rental_id = p.rental_id
GROUP BY cat.name
) AS total_category_revenue) AS total_store_revenue,
CAST(SUM(category_revenue) * 100.0 /
( SELECT SUM(category_revenue) FROM
( SELECT cat2.name AS category, SUM(p2.amount) AS category_revenue FROM category cat2
JOIN film_category fc2 ON cat2.category_id = fc2.category_id
JOIN inventory i2 ON fc2.film_id = i2.film_id
JOIN rental r2 ON i2.inventory_id = r2.inventory_id
JOIN payment p2 ON r2.rental_id = p2.rental_id
GROUP BY cat2.name) AS total_revenue
) AS DECIMAL(10,2) ) AS revenue_percentage
FROM 
( SELECT cat.name AS category, SUM(p.amount) AS category_revenue FROM category cat
JOIN film_category fc ON cat.category_id = fc.category_id
JOIN inventory i ON fc.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN payment p ON r.rental_id = p.rental_id
GROUP BY cat.name ) AS category_data
GROUP BY category
ORDER BY category_revenue DESC;

--- Q5 END ---

--- Q6: Which staff member processed the highest number of transactions above the average staff workload? ---

SELECT s.staff_id, s.first_name, s.last_name, COUNT(r.rental_id) AS transaction_count
FROM staff s
JOIN rental r ON s.staff_id = r.staff_id
GROUP BY s.staff_id, s.first_name, s.last_name
HAVING COUNT(r.rental_id) >
( SELECT AVG(staff_transaction_count * 1.0)
FROM (
SELECT s2.staff_id, COUNT(r2.rental_id) AS staff_transaction_count
FROM staff s2
JOIN rental r2 ON s2.staff_id = r2.staff_id
GROUP BY s2.staff_id) AS staff_workload 
) 
ORDER BY transaction_count DESC;

--- Q6 END ---

--- Q7: What is the customer lifetime value ranking using a subquery-based rank calculation? ---

SELECT c.customer_id, c.first_name, c.last_name,
SUM(p.amount) AS customer_lifetime_value,
1 +
( SELECT COUNT(*) FROM
( SELECT p2.customer_id, SUM(p2.amount) AS total_spending
FROM payment p2
GROUP BY p2.customer_id
) AS customer_values
WHERE customer_values.total_spending > SUM(p.amount)
) AS clv_rank
FROM customer c
JOIN payment p  ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY clv_rank;

--- Q7 END ---