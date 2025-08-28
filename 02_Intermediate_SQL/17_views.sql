-- =====================================================================
-- 17. VIEWS AND MATERIALIZED VIEWS
-- =====================================================================

-- Create a view for film information with category and rating
CREATE OR REPLACE VIEW film_details AS
SELECT 
    f.film_id,
    f.title,
    f.description,
    f.release_year,
    f.rental_rate,
    f.rental_duration,
    f.length,
    f.rating,
    c.name AS category,
    l.name AS language
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
JOIN language l ON f.language_id = l.language_id;

-- Query the view
SELECT * FROM film_details WHERE rating = 'PG' AND category = 'Comedy';

-- Create a view for customer rental history
CREATE OR REPLACE VIEW customer_rental_history AS
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    f.title AS film_title,
    r.rental_date,
    r.return_date,
    p.amount AS payment_amount
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
LEFT JOIN payment p ON r.rental_id = p.rental_id;

-- Query the view
SELECT * FROM customer_rental_history WHERE customer_id = 1;

-- Create a view for store performance
CREATE OR REPLACE VIEW store_performance AS
SELECT
    s.store_id,
    s.manager_staff_id,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT r.rental_id) AS rental_count,
    SUM(p.amount) AS total_revenue
FROM store s
LEFT JOIN staff st ON s.manager_staff_id = st.staff_id
LEFT JOIN customer c ON s.store_id = c.store_id
LEFT JOIN rental r ON c.customer_id = r.customer_id
LEFT JOIN payment p ON r.rental_id = p.rental_id
GROUP BY s.store_id, s.manager_staff_id;

-- Query the view
SELECT * FROM store_performance;

-- Create a materialized view for frequently run expensive queries
CREATE MATERIALIZED VIEW film_category_stats AS
SELECT
    c.name AS category,
    COUNT(f.film_id) AS film_count,
    AVG(f.rental_rate) AS avg_rental_rate,
    MIN(f.rental_rate) AS min_rental_rate,
    MAX(f.rental_rate) AS max_rental_rate,
    AVG(f.length) AS avg_length_minutes,
    COUNT(DISTINCT fa.actor_id) AS actor_count
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
JOIN film_actor fa ON f.film_id = fa.film_id
GROUP BY c.name;

-- Query the materialized view
SELECT * FROM film_category_stats;

-- Refresh the materialized view when data changes
REFRESH MATERIALIZED VIEW film_category_stats;

-- Create an updatable view
CREATE OR REPLACE VIEW active_customers AS
SELECT
    customer_id,
    store_id,
    first_name,
    last_name,
    email,
    active
FROM
    customer
WHERE
    active = 1;

-- This view can be used for inserts/updates
-- Example update:
-- UPDATE active_customers SET email = 'new_email@example.com' WHERE customer_id = 1;

-- View with WITH CHECK OPTION to prevent violating view's condition
CREATE OR REPLACE VIEW premium_films AS
SELECT
    film_id,
    title,
    rental_rate,
    replacement_cost
FROM
    film
WHERE
    rental_rate > 3
WITH CHECK OPTION;

-- This will fail because it violates the view's condition
-- UPDATE premium_films SET rental_rate = 2.99 WHERE film_id = 1;
