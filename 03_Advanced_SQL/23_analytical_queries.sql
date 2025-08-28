-- =====================================================================
-- 23. ANALYTICAL QUERIES
-- =====================================================================

-- Calculate film rental performance metrics
SELECT 
    f.title,
    c.name AS category,
    COUNT(r.rental_id) AS rental_count,
    SUM(p.amount) AS total_revenue,
    ROUND(AVG(p.amount), 2) AS avg_rental_amount,
    MIN(r.rental_date) AS first_rented,
    MAX(r.rental_date) AS last_rented,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.amount) AS median_amount
FROM 
    film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    JOIN payment p ON r.rental_id = p.rental_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
GROUP BY 
    f.film_id, f.title, c.name
HAVING 
    COUNT(r.rental_id) > 10
ORDER BY 
    total_revenue DESC
LIMIT 10;

-- Customer rental analysis with window functions
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS rental_count,
    SUM(p.amount) AS total_spending,
    DENSE_RANK() OVER (ORDER BY COUNT(r.rental_id) DESC) AS rental_rank,
    DENSE_RANK() OVER (ORDER BY SUM(p.amount) DESC) AS spending_rank,
    NTILE(4) OVER (ORDER BY SUM(p.amount) DESC) AS spending_quartile
FROM 
    customer c
    JOIN rental r ON c.customer_id = r.customer_id
    JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 
    c.customer_id, c.first_name, c.last_name
ORDER BY 
    total_spending DESC
LIMIT 10;

-- Customer segmentation by rental frequency and spending
WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        c.first_name,
        c.last_name,
        COUNT(r.rental_id) AS rental_count,
        SUM(p.amount) AS total_spending,
        NTILE(3) OVER (ORDER BY COUNT(r.rental_id)) AS frequency_segment,
        NTILE(3) OVER (ORDER BY SUM(p.amount)) AS spending_segment
    FROM 
        customer c
        JOIN rental r ON c.customer_id = r.customer_id
        JOIN payment p ON r.rental_id = p.rental_id
    GROUP BY 
        c.customer_id, c.first_name, c.last_name
)
SELECT 
    CASE 
        WHEN frequency_segment = 1 THEN 'Low'
        WHEN frequency_segment = 2 THEN 'Medium' 
        WHEN frequency_segment = 3 THEN 'High'
    END AS rental_frequency,
    CASE 
        WHEN spending_segment = 1 THEN 'Low'
        WHEN spending_segment = 2 THEN 'Medium' 
        WHEN spending_segment = 3 THEN 'High'
    END AS spending_level,
    COUNT(*) AS customer_count,
    ROUND(AVG(rental_count), 2) AS avg_rentals,
    ROUND(AVG(total_spending), 2) AS avg_spending
FROM 
    customer_metrics
GROUP BY 
    frequency_segment, spending_segment
ORDER BY 
    frequency_segment, spending_segment;

-- Film popularity over time (month by month)
SELECT 
    DATE_TRUNC('month', r.rental_date) AS rental_month,
    c.name AS category,
    COUNT(*) AS rental_count,
    RANK() OVER (PARTITION BY DATE_TRUNC('month', r.rental_date) ORDER BY COUNT(*) DESC) AS category_rank
FROM 
    rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
GROUP BY 
    DATE_TRUNC('month', r.rental_date), c.name
ORDER BY 
    rental_month, category_rank
LIMIT 20;

-- Time-series analysis: daily rental counts with moving averages
SELECT 
    DATE_TRUNC('day', rental_date)::date AS rental_day,
    COUNT(*) AS daily_rentals,
    ROUND(AVG(COUNT(*)) OVER (ORDER BY DATE_TRUNC('day', rental_date) 
                             ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS moving_avg_7day,
    ROUND(AVG(COUNT(*)) OVER (ORDER BY DATE_TRUNC('day', rental_date) 
                             ROWS BETWEEN 13 PRECEDING AND CURRENT ROW), 2) AS moving_avg_14day
FROM 
    rental
GROUP BY 
    DATE_TRUNC('day', rental_date)
ORDER BY 
    rental_day
LIMIT 30;

-- Customer retention analysis
WITH customer_monthly_activity AS (
    SELECT 
        c.customer_id,
        TO_CHAR(DATE_TRUNC('month', r.rental_date), 'YYYY-MM') AS rental_month,
        COUNT(*) AS rental_count
    FROM 
        customer c
        JOIN rental r ON c.customer_id = r.customer_id
    GROUP BY 
        c.customer_id, DATE_TRUNC('month', r.rental_date)
),
months_active AS (
    SELECT 
        customer_id,
        COUNT(DISTINCT rental_month) AS active_months,
        MIN(rental_month) AS first_active_month,
        MAX(rental_month) AS last_active_month
    FROM 
        customer_monthly_activity
    GROUP BY 
        customer_id
)
SELECT 
    active_months,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentage
FROM 
    months_active
GROUP BY 
    active_months
ORDER BY 
    active_months;

-- RFM (Recency, Frequency, Monetary) analysis
WITH customer_rfm AS (
    SELECT 
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        MAX(r.rental_date) AS last_rental_date,
        COUNT(r.rental_id) AS frequency,
        SUM(p.amount) AS monetary
    FROM 
        customer c
        JOIN rental r ON c.customer_id = r.customer_id
        JOIN payment p ON r.rental_id = p.rental_id
    GROUP BY 
        c.customer_id, c.first_name, c.last_name
),
rfm_scores AS (
    SELECT 
        customer_id,
        customer_name,
        last_rental_date,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY last_rental_date) AS recency_score,
        NTILE(5) OVER (ORDER BY frequency) AS frequency_score,
        NTILE(5) OVER (ORDER BY monetary) AS monetary_score
    FROM 
        customer_rfm
)
SELECT 
    customer_id,
    customer_name,
    recency_score,
    frequency_score,
    monetary_score,
    (recency_score + frequency_score + monetary_score) / 3.0 AS rfm_score,
    CASE
        WHEN recency_score >= 4 AND frequency_score >= 4 AND monetary_score >= 4 THEN 'Champions'
        WHEN recency_score >= 3 AND frequency_score >= 3 AND monetary_score >= 3 THEN 'Loyal Customers'
        WHEN recency_score >= 3 AND frequency_score >= 1 AND monetary_score >= 2 THEN 'Potential Loyalists'
        WHEN recency_score >= 4 AND frequency_score <= 2 AND monetary_score <= 2 THEN 'New Customers'
        WHEN recency_score <= 2 AND frequency_score >= 3 AND monetary_score >= 3 THEN 'At Risk Customers'
        WHEN recency_score <= 2 AND frequency_score <= 2 AND monetary_score <= 2 THEN 'Hibernating Customers'
        ELSE 'Others'
    END AS customer_segment
FROM 
    rfm_scores
ORDER BY 
    rfm_score DESC
LIMIT 10;
