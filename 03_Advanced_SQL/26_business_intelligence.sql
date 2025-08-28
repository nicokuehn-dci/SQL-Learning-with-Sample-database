-- =====================================================================
-- 26. BUSINESS INTELLIGENCE QUERIES
-- =====================================================================

-- 1. Customer Lifetime Value (CLV) Analysis
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(DISTINCT r.rental_id) AS total_rentals,
    SUM(p.amount) AS total_revenue,
    MIN(r.rental_date) AS first_rental,
    MAX(r.rental_date) AS last_rental,
    MAX(r.rental_date) - MIN(r.rental_date) AS customer_lifespan,
    ROUND(SUM(p.amount) / GREATEST(EXTRACT(DAY FROM MAX(r.rental_date) - MIN(r.rental_date)), 1) * 30, 2) AS monthly_value,
    ROUND(SUM(p.amount) / GREATEST(EXTRACT(DAY FROM MAX(r.rental_date) - MIN(r.rental_date)), 1) * 365, 2) AS annual_value
FROM 
    customer c
    JOIN rental r ON c.customer_id = r.customer_id
    JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 
    c.customer_id, c.first_name, c.last_name
HAVING 
    COUNT(DISTINCT r.rental_id) > 5
ORDER BY 
    total_revenue DESC
LIMIT 20;

-- 2. Store Performance Comparison
WITH store_metrics AS (
    SELECT 
        s.store_id,
        COUNT(DISTINCT c.customer_id) AS customer_count,
        COUNT(r.rental_id) AS rental_count,
        SUM(p.amount) AS total_revenue,
        COUNT(DISTINCT DATE_TRUNC('day', r.rental_date)) AS days_with_rentals,
        SUM(p.amount) / GREATEST(COUNT(DISTINCT DATE_TRUNC('day', r.rental_date)), 1) AS daily_revenue
    FROM 
        store s
        JOIN staff st ON s.manager_staff_id = st.staff_id
        JOIN customer c ON s.store_id = c.store_id
        JOIN rental r ON c.customer_id = r.customer_id
        JOIN payment p ON r.rental_id = p.rental_id
    GROUP BY 
        s.store_id
)
SELECT 
    store_id,
    customer_count,
    rental_count,
    total_revenue,
    ROUND(total_revenue / customer_count, 2) AS revenue_per_customer,
    ROUND(rental_count::numeric / customer_count, 2) AS rentals_per_customer,
    ROUND(daily_revenue, 2) AS avg_daily_revenue
FROM 
    store_metrics
ORDER BY 
    store_id;

-- 3. Inventory Turnover Analysis
WITH inventory_metrics AS (
    SELECT 
        i.inventory_id,
        f.film_id,
        f.title,
        c.name AS category,
        COUNT(r.rental_id) AS rental_count,
        MIN(r.rental_date) AS first_rental,
        MAX(r.rental_date) AS last_rental,
        MAX(r.rental_date) - MIN(r.rental_date) AS active_period
    FROM 
        inventory i
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
        LEFT JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY 
        i.inventory_id, f.film_id, f.title, c.name
    HAVING 
        COUNT(r.rental_id) > 0
)
SELECT 
    film_id,
    title,
    category,
    COUNT(*) AS inventory_count,
    SUM(rental_count) AS total_rentals,
    ROUND(AVG(rental_count), 2) AS avg_rentals_per_copy,
    MIN(first_rental) AS first_rental_date,
    MAX(last_rental) AS last_rental_date,
    ROUND(SUM(rental_count) / (EXTRACT(DAY FROM MAX(last_rental) - MIN(first_rental)) / 30), 2) AS monthly_turnover
FROM 
    inventory_metrics
GROUP BY 
    film_id, title, category
HAVING 
    COUNT(*) > 1
ORDER BY 
    avg_rentals_per_copy DESC
LIMIT 20;

-- 4. Identifying Seasonal Trends
SELECT 
    EXTRACT(YEAR FROM r.rental_date) AS year,
    EXTRACT(MONTH FROM r.rental_date) AS month,
    TO_CHAR(DATE_TRUNC('month', r.rental_date), 'Month') AS month_name,
    c.name AS category,
    COUNT(*) AS rental_count,
    SUM(p.amount) AS revenue
FROM 
    rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
    JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 
    year, month, month_name, c.name
ORDER BY 
    year, month, revenue DESC;

-- 5. Market Basket Analysis (frequently rented together)
WITH customer_rental_periods AS (
    SELECT 
        r.customer_id,
        DATE_TRUNC('day', r.rental_date) AS rental_day,
        f.film_id,
        f.title
    FROM 
        rental r
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
),
film_pairs AS (
    SELECT 
        a.title AS film_a,
        b.title AS film_b,
        COUNT(*) AS rented_together_count
    FROM 
        customer_rental_periods a
        JOIN customer_rental_periods b ON 
            a.customer_id = b.customer_id AND
            a.rental_day = b.rental_day AND
            a.film_id < b.film_id
    GROUP BY 
        a.title, b.title
    HAVING 
        COUNT(*) > 1
)
SELECT 
    film_a,
    film_b,
    rented_together_count
FROM 
    film_pairs
ORDER BY 
    rented_together_count DESC
LIMIT 20;

-- 6. Customer Segmentation by Spending Patterns
WITH customer_spending AS (
    SELECT 
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        EXTRACT(MONTH FROM p.payment_date) AS month,
        SUM(p.amount) AS monthly_spending
    FROM 
        customer c
        JOIN payment p ON c.customer_id = p.customer_id
    GROUP BY 
        c.customer_id, c.first_name, c.last_name, EXTRACT(MONTH FROM p.payment_date)
),
customer_stats AS (
    SELECT 
        customer_id,
        customer_name,
        AVG(monthly_spending) AS avg_monthly_spending,
        STDDEV(monthly_spending) AS stddev_spending,
        MAX(monthly_spending) - MIN(monthly_spending) AS spending_range,
        COUNT(DISTINCT month) AS active_months
    FROM 
        customer_spending
    GROUP BY 
        customer_id, customer_name
    HAVING 
        COUNT(DISTINCT month) > 1
)
SELECT 
    customer_id,
    customer_name,
    ROUND(avg_monthly_spending, 2) AS avg_monthly_spending,
    ROUND(stddev_spending, 2) AS spending_volatility,
    ROUND(spending_range, 2) AS spending_range,
    active_months,
    CASE
        WHEN stddev_spending / NULLIF(avg_monthly_spending, 0) < 0.1 THEN 'Consistent'
        WHEN stddev_spending / NULLIF(avg_monthly_spending, 0) < 0.3 THEN 'Moderately Variable'
        ELSE 'Highly Variable'
    END AS spending_pattern
FROM 
    customer_stats
ORDER BY 
    avg_monthly_spending DESC
LIMIT 20;

-- 7. Employee Performance Analysis
SELECT 
    s.staff_id,
    s.first_name || ' ' || s.last_name AS staff_name,
    COUNT(r.rental_id) AS rentals_processed,
    SUM(p.amount) AS revenue_generated,
    COUNT(DISTINCT c.customer_id) AS unique_customers,
    ROUND(SUM(p.amount) / COUNT(r.rental_id), 2) AS avg_transaction_value,
    COUNT(DISTINCT DATE_TRUNC('day', r.rental_date)) AS days_worked,
    ROUND(COUNT(r.rental_id)::numeric / COUNT(DISTINCT DATE_TRUNC('day', r.rental_date)), 2) AS avg_daily_rentals
FROM 
    staff s
    JOIN rental r ON s.staff_id = r.staff_id
    JOIN payment p ON r.rental_id = p.rental_id
    JOIN customer c ON r.customer_id = c.customer_id
GROUP BY 
    s.staff_id, s.first_name, s.last_name
ORDER BY 
    revenue_generated DESC;

-- 8. Forecasting Future Inventory Needs
WITH monthly_film_rentals AS (
    SELECT 
        f.film_id,
        f.title,
        DATE_TRUNC('month', r.rental_date) AS rental_month,
        COUNT(*) AS rental_count
    FROM 
        film f
        JOIN inventory i ON f.film_id = i.film_id
        JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY 
        f.film_id, f.title, DATE_TRUNC('month', r.rental_date)
),
film_trend AS (
    SELECT 
        film_id,
        title,
        CORR(
            EXTRACT(EPOCH FROM rental_month), 
            rental_count
        ) AS rental_trend,
        COUNT(DISTINCT rental_month) AS months_with_rentals,
        AVG(rental_count) AS avg_monthly_rentals,
        STDDEV(rental_count) AS stddev_rentals
    FROM 
        monthly_film_rentals
    GROUP BY 
        film_id, title
    HAVING 
        COUNT(DISTINCT rental_month) > 2
)
SELECT 
    ft.film_id,
    ft.title,
    ft.rental_trend,
    ft.months_with_rentals,
    ROUND(ft.avg_monthly_rentals, 2) AS avg_monthly_rentals,
    ROUND(ft.stddev_rentals, 2) AS stddev_rentals,
    COUNT(i.inventory_id) AS current_inventory,
    ROUND(ft.avg_monthly_rentals / GREATEST(COUNT(i.inventory_id), 1), 2) AS rentals_per_copy,
    CASE
        WHEN ft.rental_trend > 0.5 THEN 'Increasing Demand'
        WHEN ft.rental_trend < -0.5 THEN 'Decreasing Demand'
        ELSE 'Stable Demand'
    END AS demand_pattern,
    CASE
        WHEN ft.avg_monthly_rentals > COUNT(i.inventory_id) * 3 THEN 'Need More Inventory'
        WHEN ft.avg_monthly_rentals < COUNT(i.inventory_id) THEN 'Excess Inventory'
        ELSE 'Inventory Adequate'
    END AS inventory_status
FROM 
    film_trend ft
    JOIN inventory i ON ft.film_id = i.film_id
GROUP BY 
    ft.film_id, ft.title, ft.rental_trend, ft.months_with_rentals, ft.avg_monthly_rentals, ft.stddev_rentals
ORDER BY 
    rentals_per_copy DESC
LIMIT 20;
