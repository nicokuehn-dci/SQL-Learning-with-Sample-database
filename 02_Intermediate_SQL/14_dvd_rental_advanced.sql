-- =====================================================================
-- 14. DVD RENTAL ADVANCED QUERIES
-- =====================================================================

-- Find the top 10 most rented films
SELECT f.title, COUNT(*) AS rental_count
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
GROUP BY f.title
ORDER BY rental_count DESC
LIMIT 10;

-- Find customers who have rented more than the average number of films
WITH CustomerRentalCounts AS (
    SELECT c.customer_id, c.first_name, c.last_name, COUNT(*) AS rental_count
    FROM customer c
    JOIN rental r ON c.customer_id = r.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
),
AverageRentals AS (
    SELECT AVG(rental_count) AS avg_rental_count
    FROM CustomerRentalCounts
)
SELECT crc.first_name, crc.last_name, crc.rental_count
FROM CustomerRentalCounts crc, AverageRentals ar
WHERE crc.rental_count > ar.avg_rental_count
ORDER BY crc.rental_count DESC;

-- Find films that have never been rented
SELECT f.title, f.rental_rate
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
LEFT JOIN rental r ON i.inventory_id = r.inventory_id
WHERE r.rental_id IS NULL;

-- Calculate revenue by film category
SELECT c.name AS category, SUM(p.amount) AS revenue
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY revenue DESC;

-- Find customers who have rented films from all categories
SELECT c.customer_id, c.first_name, c.last_name, COUNT(DISTINCT fc.category_id) AS category_count
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(DISTINCT fc.category_id) = (SELECT COUNT(*) FROM category);

-- Calculate late returns and potential late fees
SELECT 
    c.first_name,
    c.last_name,
    f.title,
    r.return_date - r.rental_date AS rental_duration,
    f.rental_duration AS allowed_duration,
    CASE 
        WHEN (r.return_date - r.rental_date) > f.rental_duration 
        THEN (r.return_date - r.rental_date - f.rental_duration) * (f.rental_rate * 0.1)
        ELSE 0
    END AS late_fee
FROM rental r
JOIN customer c ON r.customer_id = c.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
WHERE r.return_date IS NOT NULL
ORDER BY late_fee DESC
LIMIT 20;