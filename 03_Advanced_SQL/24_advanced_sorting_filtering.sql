-- =====================================================================
-- 24. ADVANCED SORTING AND FILTERING TECHNIQUES
-- =====================================================================

-- 1. Custom Sorting with CASE expressions
-- Sort films by category, but put Action and Comedy at the top
SELECT 
    f.title, 
    c.name AS category
FROM 
    film f
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
ORDER BY 
    CASE 
        WHEN c.name = 'Action' THEN 1
        WHEN c.name = 'Comedy' THEN 2
        ELSE 3
    END,
    c.name,
    f.title;

-- 2. Multi-level sorting by rental metrics
-- Sort films by rental frequency, then by average payment amount
SELECT 
    f.title,
    COUNT(r.rental_id) AS rental_count,
    ROUND(AVG(p.amount), 2) AS avg_payment,
    c.name AS category
FROM 
    film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    JOIN payment p ON r.rental_id = p.rental_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
GROUP BY 
    f.film_id, f.title, c.name
ORDER BY 
    rental_count DESC,
    avg_payment DESC;

-- 3. Sorting by ratio (cost efficiency)
-- Find films with the best revenue-to-replacement cost ratio
SELECT 
    f.title,
    f.rental_rate,
    f.replacement_cost,
    COUNT(r.rental_id) AS rental_count,
    SUM(p.amount) AS total_revenue,
    ROUND(SUM(p.amount) / f.replacement_cost, 4) AS roi_ratio
FROM 
    film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 
    f.film_id, f.title, f.rental_rate, f.replacement_cost
HAVING 
    COUNT(r.rental_id) > 10
ORDER BY 
    roi_ratio DESC
LIMIT 20;

-- 4. Finding outliers with standard deviation
-- Find films with unusually high rental counts (more than 2 std dev from mean)
WITH film_stats AS (
    SELECT 
        AVG(rental_count) AS avg_rental_count,
        STDDEV(rental_count) AS stddev_rental_count
    FROM (
        SELECT 
            f.film_id,
            COUNT(r.rental_id) AS rental_count
        FROM 
            film f
            JOIN inventory i ON f.film_id = i.film_id
            JOIN rental r ON i.inventory_id = r.inventory_id
        GROUP BY 
            f.film_id
    ) AS film_rentals
),
film_rentals_with_stats AS (
    SELECT 
        f.film_id,
        f.title,
        COUNT(r.rental_id) AS rental_count,
        (SELECT avg_rental_count FROM film_stats) AS avg_rental_count,
        (SELECT stddev_rental_count FROM film_stats) AS stddev_rental_count
    FROM 
        film f
        JOIN inventory i ON f.film_id = i.film_id
        JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY 
        f.film_id, f.title
)
SELECT 
    film_id,
    title,
    rental_count,
    ROUND(avg_rental_count, 2) AS avg_rental_count,
    ROUND(stddev_rental_count, 2) AS stddev_rental_count,
    ROUND((rental_count - avg_rental_count) / stddev_rental_count, 2) AS z_score
FROM 
    film_rentals_with_stats
WHERE 
    (rental_count - avg_rental_count) / stddev_rental_count > 2
ORDER BY 
    z_score DESC;

-- 5. Dynamic pivot table (crosstab) for category rentals by month
-- First, create the crosstab extension if not already created
-- CREATE EXTENSION IF NOT EXISTS tablefunc;

-- Yearly-monthly rental counts by category
SELECT 
    c.name AS category,
    EXTRACT(YEAR FROM r.rental_date) AS rental_year,
    EXTRACT(MONTH FROM r.rental_date) AS rental_month,
    COUNT(*) AS rental_count
FROM 
    rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
GROUP BY 
    c.name, EXTRACT(YEAR FROM r.rental_date), EXTRACT(MONTH FROM r.rental_date)
ORDER BY 
    c.name, rental_year, rental_month;

-- 6. Sorting by seasonality (which films rent better in different months)
WITH film_monthly_rentals AS (
    SELECT 
        f.film_id,
        f.title,
        EXTRACT(MONTH FROM r.rental_date) AS rental_month,
        COUNT(*) AS monthly_rentals
    FROM 
        film f
        JOIN inventory i ON f.film_id = i.film_id
        JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY 
        f.film_id, f.title, EXTRACT(MONTH FROM r.rental_date)
),
film_total_rentals AS (
    SELECT 
        film_id,
        SUM(monthly_rentals) AS total_rentals
    FROM 
        film_monthly_rentals
    GROUP BY 
        film_id
)
SELECT 
    fmr.film_id,
    fmr.title,
    fmr.rental_month,
    fmr.monthly_rentals,
    ftr.total_rentals,
    ROUND(fmr.monthly_rentals * 100.0 / ftr.total_rentals, 2) AS month_percentage
FROM 
    film_monthly_rentals fmr
    JOIN film_total_rentals ftr ON fmr.film_id = ftr.film_id
WHERE 
    ftr.total_rentals > 10
ORDER BY 
    fmr.rental_month,
    month_percentage DESC;

-- 7. Detect customer rental patterns and trends
-- Find customers who increased their rental activity month-over-month
WITH monthly_customer_rentals AS (
    SELECT 
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        DATE_TRUNC('month', r.rental_date) AS rental_month,
        COUNT(*) AS rental_count
    FROM 
        customer c
        JOIN rental r ON c.customer_id = r.customer_id
    GROUP BY 
        c.customer_id, c.first_name, c.last_name, DATE_TRUNC('month', r.rental_date)
),
customer_growth AS (
    SELECT 
        customer_id,
        customer_name,
        rental_month,
        rental_count,
        LAG(rental_count) OVER (PARTITION BY customer_id ORDER BY rental_month) AS previous_month_rentals,
        rental_count - LAG(rental_count) OVER (PARTITION BY customer_id ORDER BY rental_month) AS growth
    FROM 
        monthly_customer_rentals
)
SELECT 
    customer_id,
    customer_name,
    rental_month,
    rental_count,
    previous_month_rentals,
    growth,
    CASE 
        WHEN previous_month_rentals > 0 THEN 
            ROUND((growth::numeric / previous_month_rentals) * 100, 2)
        ELSE NULL
    END AS growth_percentage
FROM 
    customer_growth
WHERE 
    growth > 0
ORDER BY 
    growth_percentage DESC NULLS LAST,
    growth DESC
LIMIT 20;

-- 8. Find customers with diverse rental preferences
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(DISTINCT c2.name) AS unique_categories,
    string_agg(DISTINCT c2.name, ', ' ORDER BY c2.name) AS categories_rented
FROM 
    customer c
    JOIN rental r ON c.customer_id = r.customer_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c2 ON fc.category_id = c2.category_id
GROUP BY 
    c.customer_id, c.first_name, c.last_name
ORDER BY 
    unique_categories DESC,
    customer_name
LIMIT 10;
