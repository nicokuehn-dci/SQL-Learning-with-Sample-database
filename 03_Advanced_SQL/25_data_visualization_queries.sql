-- =====================================================================
-- 25. DATA VISUALIZATION QUERIES
-- =====================================================================

-- 1. Heat Map Data: Rental Activity by Day of Week and Hour
SELECT 
    EXTRACT(DOW FROM rental_date) AS day_of_week,
    EXTRACT(HOUR FROM rental_date) AS hour_of_day,
    COUNT(*) AS rental_count
FROM 
    rental
GROUP BY 
    day_of_week, hour_of_day
ORDER BY 
    day_of_week, hour_of_day;

-- 2. Bar Chart Data: Top Categories by Revenue
SELECT 
    c.name AS category,
    SUM(p.amount) AS total_revenue,
    COUNT(r.rental_id) AS rental_count
FROM 
    payment p
    JOIN rental r ON p.rental_id = r.rental_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
GROUP BY 
    c.name
ORDER BY 
    total_revenue DESC;

-- 3. Line Chart Data: Daily Rental Trends
SELECT 
    DATE_TRUNC('day', rental_date)::date AS rental_day,
    COUNT(*) AS rental_count,
    SUM(p.amount) AS daily_revenue
FROM 
    rental r
    JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 
    rental_day
ORDER BY 
    rental_day;

-- 4. Pie Chart Data: Film Ratings Distribution with Revenue
SELECT 
    f.rating,
    COUNT(DISTINCT f.film_id) AS film_count,
    SUM(p.amount) AS total_revenue,
    ROUND(SUM(p.amount) * 100.0 / (SELECT SUM(amount) FROM payment), 2) AS revenue_percentage
FROM 
    film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 
    f.rating
ORDER BY 
    total_revenue DESC;

-- 5. Bubble Chart Data: Film Performance (Rentals vs Revenue vs Duration)
SELECT 
    f.film_id,
    f.title,
    f.length AS duration_minutes,
    COUNT(r.rental_id) AS rental_count,
    SUM(p.amount) AS total_revenue,
    c.name AS category
FROM 
    film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    JOIN payment p ON r.rental_id = p.rental_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
GROUP BY 
    f.film_id, f.title, f.length, c.name
HAVING 
    COUNT(r.rental_id) > 5
ORDER BY 
    total_revenue DESC
LIMIT 50;

-- 6. Treemap Data: Hierarchical View of Revenue (Category -> Film)
WITH category_revenue AS (
    SELECT 
        c.category_id,
        c.name AS category_name,
        f.film_id,
        f.title AS film_title,
        SUM(p.amount) AS revenue
    FROM 
        payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
    GROUP BY 
        c.category_id, c.name, f.film_id, f.title
),
category_totals AS (
    SELECT 
        category_id,
        category_name,
        SUM(revenue) AS category_revenue
    FROM 
        category_revenue
    GROUP BY 
        category_id, category_name
)
SELECT 
    ct.category_name,
    cr.film_title,
    cr.revenue AS film_revenue,
    ct.category_revenue,
    ROUND((cr.revenue / ct.category_revenue) * 100, 2) AS percentage_of_category
FROM 
    category_revenue cr
    JOIN category_totals ct ON cr.category_id = ct.category_id
ORDER BY 
    ct.category_revenue DESC,
    cr.revenue DESC;

-- 7. Sankey Diagram Data: Customer Flow (City -> Store -> Category)
WITH customer_category_rentals AS (
    SELECT 
        ci.city,
        co.country,
        s.store_id,
        c2.name AS category,
        COUNT(*) AS rental_count
    FROM 
        customer c
        JOIN address a ON c.address_id = a.address_id
        JOIN city ci ON a.city_id = ci.city_id
        JOIN country co ON ci.country_id = co.country_id
        JOIN store s ON c.store_id = s.store_id
        JOIN rental r ON c.customer_id = r.customer_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c2 ON fc.category_id = c2.category_id
    GROUP BY 
        ci.city, co.country, s.store_id, c2.name
    HAVING 
        COUNT(*) > 5
)
SELECT 
    city || ', ' || country AS source,
    'Store ' || store_id AS target,
    rental_count AS value
FROM 
    customer_category_rentals
UNION ALL
SELECT 
    'Store ' || store_id AS source,
    category AS target,
    rental_count AS value
FROM 
    customer_category_rentals
ORDER BY 
    source, target;

-- 8. Radar Chart Data: Film Characteristics by Category
SELECT 
    c.name AS category,
    ROUND(AVG(f.rental_rate), 2) AS avg_rental_rate,
    ROUND(AVG(f.length), 2) AS avg_length,
    ROUND(AVG(f.replacement_cost), 2) AS avg_replacement_cost,
    COUNT(f.*) AS film_count,
    ROUND(AVG(
        EXTRACT(DAY FROM 
            AVG(r.return_date - r.rental_date) OVER (PARTITION BY f.film_id)
        )
    ), 2) AS avg_rental_duration
FROM 
    category c
    JOIN film_category fc ON c.category_id = fc.category_id
    JOIN film f ON fc.film_id = f.film_id
    LEFT JOIN inventory i ON f.film_id = i.film_id
    LEFT JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY 
    c.name
ORDER BY 
    c.name;

-- 9. Calendar Heatmap Data: Rental Activity by Date
SELECT 
    DATE_TRUNC('day', rental_date)::date AS rental_date,
    EXTRACT(YEAR FROM rental_date) AS year,
    EXTRACT(MONTH FROM rental_date) AS month,
    EXTRACT(DAY FROM rental_date) AS day,
    EXTRACT(DOW FROM rental_date) AS day_of_week,
    COUNT(*) AS rental_count
FROM 
    rental
GROUP BY 
    DATE_TRUNC('day', rental_date), 
    EXTRACT(YEAR FROM rental_date),
    EXTRACT(MONTH FROM rental_date),
    EXTRACT(DAY FROM rental_date),
    EXTRACT(DOW FROM rental_date)
ORDER BY 
    rental_date;

-- 10. Funnel Chart Data: Customer Acquisition to Rental Pipeline
WITH customer_stages AS (
    SELECT 
        c.customer_id,
        c.create_date AS registration_date,
        MIN(r.rental_date) AS first_rental_date,
        COUNT(DISTINCT r.rental_id) AS total_rentals,
        COUNT(DISTINCT CASE WHEN p.amount > 0 THEN p.payment_id END) AS paid_rentals,
        SUM(p.amount) AS total_spent,
        MAX(r.rental_date) AS most_recent_rental
    FROM 
        customer c
        LEFT JOIN rental r ON c.customer_id = r.customer_id
        LEFT JOIN payment p ON r.rental_id = p.rental_id
    GROUP BY 
        c.customer_id, c.create_date
)
SELECT 
    COUNT(*) AS registered_customers,
    COUNT(CASE WHEN first_rental_date IS NOT NULL THEN 1 END) AS customers_with_rentals,
    COUNT(CASE WHEN total_rentals > 1 THEN 1 END) AS repeat_customers,
    COUNT(CASE WHEN total_rentals > 5 THEN 1 END) AS loyal_customers,
    COUNT(CASE WHEN total_spent > 50 THEN 1 END) AS high_value_customers
FROM 
    customer_stages;
