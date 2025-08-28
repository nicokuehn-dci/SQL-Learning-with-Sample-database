-- =====================================================================
-- 20. DATE AND TIME FUNCTIONS
-- =====================================================================

-- Get the current date and time in various formats
SELECT 
    CURRENT_DATE as current_date,
    CURRENT_TIME as current_time,
    CURRENT_TIMESTAMP as current_timestamp,
    NOW() as now,
    CLOCK_TIMESTAMP() as clock_timestamp;

-- Extract components from a timestamp
SELECT 
    rental_date,
    EXTRACT(YEAR FROM rental_date) AS year,
    EXTRACT(MONTH FROM rental_date) AS month,
    EXTRACT(DAY FROM rental_date) AS day,
    EXTRACT(HOUR FROM rental_date) AS hour,
    EXTRACT(MINUTE FROM rental_date) AS minute,
    EXTRACT(SECOND FROM rental_date) AS second,
    EXTRACT(DOW FROM rental_date) AS day_of_week,  -- 0 (Sunday) to 6 (Saturday)
    EXTRACT(DOY FROM rental_date) AS day_of_year
FROM rental
LIMIT 5;

-- Format date/time values
SELECT 
    rental_date,
    TO_CHAR(rental_date, 'YYYY-MM-DD') AS formatted_date,
    TO_CHAR(rental_date, 'HH24:MI:SS') AS formatted_time,
    TO_CHAR(rental_date, 'Month DD, YYYY') AS long_date,
    TO_CHAR(rental_date, 'FMDay, FMDD FMMonth YYYY') AS custom_format
FROM rental
LIMIT 5;

-- Date/time arithmetic
SELECT 
    rental_date,
    return_date,
    return_date - rental_date AS rental_duration,
    EXTRACT(DAY FROM (return_date - rental_date)) AS rental_days,
    EXTRACT(HOUR FROM (return_date - rental_date)) AS rental_hours
FROM rental
WHERE return_date IS NOT NULL
LIMIT 5;

-- Adding and subtracting intervals
SELECT 
    rental_date,
    rental_date + INTERVAL '3 days' AS due_date,
    rental_date + INTERVAL '1 week' AS week_later,
    rental_date - INTERVAL '1 month' AS month_before,
    rental_date + INTERVAL '2 hours 30 minutes' AS specific_interval
FROM rental
LIMIT 5;

-- OVERLAPS operator for period comparison
SELECT 
    r1.rental_id, r1.rental_date, r1.return_date,
    r2.rental_id, r2.rental_date, r2.return_date,
    (r1.rental_date, r1.return_date) OVERLAPS (r2.rental_date, r2.return_date) AS periods_overlap
FROM 
    rental r1,
    rental r2
WHERE 
    r1.rental_id < r2.rental_id
    AND r1.inventory_id = r2.inventory_id  -- Same inventory item
    AND (r1.rental_date, COALESCE(r1.return_date, NOW())) OVERLAPS 
        (r2.rental_date, COALESCE(r2.return_date, NOW()))
LIMIT 5;

-- Date range filtering
SELECT 
    rental_id,
    rental_date,
    return_date
FROM 
    rental
WHERE 
    rental_date BETWEEN '2005-05-24' AND '2005-05-26'
ORDER BY 
    rental_date;

-- Date-based grouping and aggregation
-- Monthly rental counts
SELECT 
    EXTRACT(YEAR FROM rental_date) AS rental_year,
    EXTRACT(MONTH FROM rental_date) AS rental_month,
    COUNT(*) AS rental_count
FROM 
    rental
GROUP BY 
    EXTRACT(YEAR FROM rental_date),
    EXTRACT(MONTH FROM rental_date)
ORDER BY 
    rental_year,
    rental_month;

-- Day of week patterns
SELECT 
    EXTRACT(DOW FROM rental_date) AS day_of_week,
    TO_CHAR(rental_date, 'Day') AS day_name,
    COUNT(*) AS rental_count
FROM 
    rental
GROUP BY 
    EXTRACT(DOW FROM rental_date),
    TO_CHAR(rental_date, 'Day')
ORDER BY 
    day_of_week;

-- Time of day patterns (hourly)
SELECT 
    EXTRACT(HOUR FROM rental_date) AS hour_of_day,
    COUNT(*) AS rental_count
FROM 
    rental
GROUP BY 
    EXTRACT(HOUR FROM rental_date)
ORDER BY 
    hour_of_day;

-- Finding rentals that are overdue (assuming 3-day rental policy)
SELECT 
    r.rental_id,
    c.first_name,
    c.last_name,
    f.title AS film_title,
    r.rental_date,
    r.rental_date + INTERVAL '3 days' AS due_date,
    r.return_date,
    CASE
        WHEN r.return_date IS NULL THEN 'Still out'
        WHEN r.return_date > r.rental_date + INTERVAL '3 days' THEN 'Returned late'
        ELSE 'Returned on time'
    END AS status,
    CASE
        WHEN r.return_date IS NULL THEN EXTRACT(DAY FROM (NOW() - (r.rental_date + INTERVAL '3 days')))
        WHEN r.return_date > r.rental_date + INTERVAL '3 days' THEN EXTRACT(DAY FROM (r.return_date - (r.rental_date + INTERVAL '3 days')))
        ELSE 0
    END AS days_overdue
FROM 
    rental r
    JOIN customer c ON r.customer_id = c.customer_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
WHERE 
    r.return_date IS NULL OR r.return_date > r.rental_date + INTERVAL '3 days'
ORDER BY 
    days_overdue DESC
LIMIT 10;
