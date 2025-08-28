# SQL Learning Path - DVD Rental Database

Welcome to the DVD Rental SQL Learning Path! This guide will help you navigate through the SQL examples in this collection in a structured, educational manner. The exercises are organized by difficulty level and concept, with questions to test your understanding.

## How to Use This Guide

1. Start with the Basic concepts and move progressively to Advanced
2. For each topic:
   - Read the explanation
   - Review the related SQL file(s)
   - Try to answer the practice questions
   - Check your answers with the provided solutions
   - Experiment by modifying the queries

## Getting Started

Before beginning, make sure you have:
1. PostgreSQL installed
2. Restored the dvdrental database from the dvdrental.tar file
3. Basic understanding of SQL syntax

## Level 1: SQL Fundamentals

### Basic Queries (File: 3_basic_queries.sql)

**Concepts covered:**
- SELECT statements
- Column selection
- Filtering with WHERE
- Column aliases

**Practice Questions:**
1. Q: How would you retrieve all columns from the customer table?
2. Q: Write a query to find all customers with the first name "Mary"
3. Q: How would you list the titles and rental rates of all films?

<details>
<summary>Click to see answers</summary>

1. A: `SELECT * FROM customer;`
2. A: `SELECT * FROM customer WHERE first_name = 'Mary';`
3. A: `SELECT title, rental_rate FROM film;`
</details>

### Filtering and Subqueries (File: 4_filtering_with_subqueries.sql)

**Concepts covered:**
- Complex WHERE conditions
- Logical operators (AND, OR, NOT)
- Subqueries in WHERE clauses

**Practice Questions:**
1. Q: Find all films with rental rate greater than $4.00
2. Q: Find customers who have rented films with replacement cost over $20
3. Q: List films that have never been rented

<details>
<summary>Click to see answers</summary>

1. A: `SELECT title, rental_rate FROM film WHERE rental_rate > 4.00;`
2. A: 
```sql
SELECT DISTINCT c.customer_id, c.first_name, c.last_name
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
WHERE f.replacement_cost > 20;
```
3. A: 
```sql
SELECT f.film_id, f.title
FROM film f
WHERE f.film_id NOT IN (
    SELECT DISTINCT i.film_id
    FROM inventory i
    JOIN rental r ON i.inventory_id = r.inventory_id
);
```
</details>

## Level 2: Joining Tables

### Basic Joins (File: 5_joins.sql)

**Concepts covered:**
- INNER JOIN
- LEFT/RIGHT JOIN
- Table aliases
- Multiple table joins

**Practice Questions:**
1. Q: Write a query to join the customer table with the address table
2. Q: Find all films in the 'Comedy' category
3. Q: List all stores with their address and city information

<details>
<summary>Click to see answers</summary>

1. A: 
```sql
SELECT c.customer_id, c.first_name, c.last_name, a.address, a.district
FROM customer c
JOIN address a ON c.address_id = a.address_id;
```
2. A:
```sql
SELECT f.title
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
WHERE c.name = 'Comedy';
```
3. A:
```sql
SELECT s.store_id, a.address, ci.city
FROM store s
JOIN address a ON s.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id;
```
</details>

### Advanced Joins (File: 11_advanced_joins.sql)

**Concepts covered:**
- FULL OUTER JOIN
- SELF JOIN
- CROSS JOIN
- Anti-joins using NOT EXISTS

**Practice Questions:**
1. Q: Find all customers who have never made a rental
2. Q: Use a self join on the film table to find films with similar lengths
3. Q: Perform a cross join between the categories and languages tables

<details>
<summary>Click to see answers</summary>

1. A:
```sql
SELECT c.*
FROM customer c
LEFT JOIN rental r ON c.customer_id = r.customer_id
WHERE r.rental_id IS NULL;
```
2. A:
```sql
SELECT f1.title, f1.length, f2.title, f2.length
FROM film f1
JOIN film f2 ON f1.film_id < f2.film_id
WHERE ABS(f1.length - f2.length) <= 2;
```
3. A:
```sql
SELECT c.name AS category, l.name AS language
FROM category c
CROSS JOIN language l;
```
</details>

## Level 3: Data Aggregation

### Sorting and Paging (File: 6_sorting_and_ordering.sql)

**Concepts covered:**
- ORDER BY clause
- Sorting by multiple columns
- LIMIT and OFFSET
- Sorting direction (ASC, DESC)

**Practice Questions:**
1. Q: List the top 10 longest films
2. Q: Find customers sorted alphabetically by last name, then first name
3. Q: Retrieve films 11-20 when sorted by rental rate (highest to lowest)

<details>
<summary>Click to see answers</summary>

1. A: `SELECT title, length FROM film ORDER BY length DESC LIMIT 10;`
2. A: `SELECT customer_id, last_name, first_name FROM customer ORDER BY last_name, first_name;`
3. A: `SELECT title, rental_rate FROM film ORDER BY rental_rate DESC LIMIT 10 OFFSET 10;`
</details>

### Aggregation and Grouping (File: 7_aggregation_and_grouping.sql)

**Concepts covered:**
- Aggregate functions (COUNT, SUM, AVG)
- GROUP BY clause
- HAVING clause
- Complex grouping

**Practice Questions:**
1. Q: Count how many films are in each category
2. Q: Find the average rental rate by rating
3. Q: List customers who have rented more than 40 films

<details>
<summary>Click to see answers</summary>

1. A:
```sql
SELECT c.name, COUNT(*) AS film_count
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY film_count DESC;
```
2. A:
```sql
SELECT rating, AVG(rental_rate) AS avg_rental_rate
FROM film
GROUP BY rating
ORDER BY avg_rental_rate DESC;
```
3. A:
```sql
SELECT c.customer_id, c.first_name, c.last_name, COUNT(*) AS rental_count
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(*) > 40
ORDER BY rental_count DESC;
```
</details>

## Level 4: Advanced SQL Techniques

### Window Functions (File: 12_window_functions.sql)

**Concepts covered:**
- Ranking functions (ROW_NUMBER, RANK, DENSE_RANK)
- Analytical functions (LAG, LEAD)
- Partitioning data
- Calculating running totals

**Practice Questions:**
1. Q: Rank films by rental rate within each category
2. Q: Calculate the running total of payments for each customer over time
3. Q: For each customer, find the days elapsed between consecutive rentals

<details>
<summary>Click to see answers</summary>

1. A:
```sql
SELECT 
    f.title,
    c.name AS category,
    f.rental_rate,
    RANK() OVER(PARTITION BY c.name ORDER BY f.rental_rate DESC) AS rank_in_category
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
ORDER BY c.name, rank_in_category;
```
2. A:
```sql
SELECT
    customer_id,
    payment_date,
    amount,
    SUM(amount) OVER(PARTITION BY customer_id ORDER BY payment_date) AS running_total
FROM payment
ORDER BY customer_id, payment_date;
```
3. A:
```sql
SELECT
    customer_id,
    rental_date,
    LAG(rental_date) OVER(PARTITION BY customer_id ORDER BY rental_date) AS previous_rental,
    rental_date - LAG(rental_date) OVER(PARTITION BY customer_id ORDER BY rental_date) AS days_since_last_rental
FROM rental
ORDER BY customer_id, rental_date;
```
</details>

### Common Table Expressions (File: 13_common_table_expressions.sql)

**Concepts covered:**
- WITH clause
- Temporary result sets
- Recursive CTEs
- Multiple CTEs

**Practice Questions:**
1. Q: Use a CTE to find customers who have rented films from all categories
2. Q: Create a recursive CTE to generate a date series for one month
3. Q: Use multiple CTEs to analyze customer rental frequency and payment amounts

<details>
<summary>Click to see answers</summary>

1. A:
```sql
WITH CategoryCount AS (
    SELECT COUNT(*) AS total_categories FROM category
),
CustomerCategories AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COUNT(DISTINCT fc.category_id) AS categories_rented
    FROM customer c
    JOIN rental r ON c.customer_id = r.customer_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
    JOIN film_category fc ON f.film_id = fc.film_id
    GROUP BY c.customer_id, c.first_name, c.last_name
)
SELECT cc.customer_id, cc.first_name, cc.last_name
FROM CustomerCategories cc, CategoryCount ct
WHERE cc.categories_rented = ct.total_categories;
```
2. A:
```sql
WITH RECURSIVE DateSeries AS (
    SELECT CURRENT_DATE AS date
    UNION ALL
    SELECT date + 1
    FROM DateSeries
    WHERE date < CURRENT_DATE + 30
)
SELECT date FROM DateSeries;
```
3. A:
```sql
WITH RentalCounts AS (
    SELECT
        customer_id,
        COUNT(*) AS rental_count
    FROM rental
    GROUP BY customer_id
),
PaymentTotals AS (
    SELECT
        customer_id,
        SUM(amount) AS total_spent
    FROM payment
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    rc.rental_count,
    pt.total_spent,
    pt.total_spent / rc.rental_count AS avg_payment_per_rental
FROM customer c
JOIN RentalCounts rc ON c.customer_id = rc.customer_id
JOIN PaymentTotals pt ON c.customer_id = pt.customer_id
ORDER BY avg_payment_per_rental DESC;
```
</details>

## Level 5: Business Intelligence

### Analytical Queries (File: 23_analytical_queries.sql)

**Concepts covered:**
- Complex metrics calculation
- Customer segmentation
- Time-series analysis
- RFM (Recency, Frequency, Monetary) analysis

**Practice Questions:**
1. Q: Segment customers into quartiles based on their total spending
2. Q: Analyze rental trends by day of week
3. Q: Calculate month-over-month growth in rental revenue

<details>
<summary>Click to see answers</summary>

1. A:
```sql
WITH CustomerSpending AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(p.amount) AS total_spent
    FROM customer c
    JOIN payment p ON c.customer_id = p.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
)
SELECT
    customer_id,
    first_name,
    last_name,
    total_spent,
    NTILE(4) OVER(ORDER BY total_spent) AS spending_quartile
FROM CustomerSpending
ORDER BY spending_quartile, total_spent DESC;
```
2. A:
```sql
SELECT
    EXTRACT(DOW FROM rental_date) AS day_of_week,
    TO_CHAR(rental_date, 'Day') AS day_name,
    COUNT(*) AS rental_count
FROM rental
GROUP BY day_of_week, day_name
ORDER BY day_of_week;
```
3. A:
```sql
WITH MonthlyRevenue AS (
    SELECT
        DATE_TRUNC('month', payment_date) AS month,
        SUM(amount) AS revenue
    FROM payment
    GROUP BY month
    ORDER BY month
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER(ORDER BY month) AS prev_month_revenue,
    revenue - LAG(revenue) OVER(ORDER BY month) AS absolute_change,
    CASE
        WHEN LAG(revenue) OVER(ORDER BY month) > 0 
        THEN ROUND(100 * (revenue - LAG(revenue) OVER(ORDER BY month)) / LAG(revenue) OVER(ORDER BY month), 2)
        ELSE NULL
    END AS percentage_growth
FROM MonthlyRevenue;
```
</details>

### Business Intelligence Queries (File: 26_business_intelligence.sql)

**Concepts covered:**
- Customer Lifetime Value
- Inventory turnover analysis
- Market basket analysis
- Forecasting and trend identification

**Practice Questions:**
1. Q: Calculate the average Customer Lifetime Value (CLV)
2. Q: Identify which film categories have the highest inventory turnover
3. Q: Perform a simple market basket analysis to find films often rented together

<details>
<summary>Click to see answers</summary>

1. A:
```sql
WITH CustomerValue AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        MIN(r.rental_date) AS first_rental,
        MAX(r.rental_date) AS last_rental,
        MAX(r.rental_date) - MIN(r.rental_date) AS customer_lifespan,
        SUM(p.amount) AS total_spent,
        SUM(p.amount) / GREATEST(EXTRACT(DAY FROM MAX(r.rental_date) - MIN(r.rental_date)), 1) * 365 AS annual_value
    FROM customer c
    JOIN rental r ON c.customer_id = r.customer_id
    JOIN payment p ON r.rental_id = p.rental_id
    GROUP BY c.customer_id, c.first_name, c.last_name
    HAVING MAX(r.rental_date) - MIN(r.rental_date) > 0
)
SELECT AVG(annual_value) AS average_customer_lifetime_value
FROM CustomerValue;
```
2. A:
```sql
WITH CategoryRentals AS (
    SELECT
        c.category_id,
        c.name AS category_name,
        COUNT(r.rental_id) AS rental_count,
        COUNT(DISTINCT i.inventory_id) AS inventory_count
    FROM category c
    JOIN film_category fc ON c.category_id = fc.category_id
    JOIN film f ON fc.film_id = f.film_id
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY c.category_id, c.name
)
SELECT
    category_name,
    rental_count,
    inventory_count,
    ROUND(rental_count::numeric / inventory_count, 2) AS turnover_ratio
FROM CategoryRentals
ORDER BY turnover_ratio DESC;
```
3. A:
```sql
WITH FilmRentals AS (
    SELECT
        r.customer_id,
        r.rental_id,
        i.film_id,
        f.title,
        DATE_TRUNC('day', r.rental_date) AS rental_day
    FROM rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
)
SELECT
    f1.title AS film1,
    f2.title AS film2,
    COUNT(*) AS rented_together_count
FROM FilmRentals f1
JOIN FilmRentals f2 ON
    f1.customer_id = f2.customer_id AND
    f1.rental_day = f2.rental_day AND
    f1.film_id < f2.film_id
GROUP BY f1.title, f2.title
HAVING COUNT(*) > 3
ORDER BY rented_together_count DESC
LIMIT 10;
```
</details>

## Level 6: Special Topics

### Mathematical Functions (File: 27_mathematical_functions.sql)

**Concepts covered:**
- Basic math operations
- Statistical calculations
- Rounding and truncation
- Advanced numeric functions

**Practice Questions:**
1. Q: Find the average, standard deviation, and variance of film rental rates
2. Q: Calculate the ratio between rental rate and replacement cost for each film
3. Q: Create a histogram of film lengths in 20-minute buckets

<details>
<summary>Click to see answers</summary>

1. A:
```sql
SELECT
    AVG(rental_rate) AS average_rate,
    STDDEV(rental_rate) AS standard_deviation,
    VARIANCE(rental_rate) AS variance
FROM film;
```
2. A:
```sql
SELECT
    film_id,
    title,
    rental_rate,
    replacement_cost,
    ROUND(rental_rate / replacement_cost * 100, 2) AS rate_percent
FROM film
ORDER BY rate_percent DESC;
```
3. A:
```sql
SELECT
    WIDTH_BUCKET(length, 0, 200, 10) AS bucket,
    (WIDTH_BUCKET(length, 0, 200, 10) - 1) * 20 || '-' || WIDTH_BUCKET(length, 0, 200, 10) * 20 || ' minutes' AS length_range,
    COUNT(*) AS film_count
FROM film
GROUP BY bucket
ORDER BY bucket;
```
</details>

### String Functions (File: 28_string_functions.sql)

**Concepts covered:**
- String manipulation
- Pattern matching
- Regular expressions
- Text formatting

**Practice Questions:**
1. Q: Create email addresses for all customers using their first and last names
2. Q: Extract the first word from each film title
3. Q: Find all films with titles containing exactly 3 words

<details>
<summary>Click to see answers</summary>

1. A:
```sql
SELECT
    customer_id,
    first_name,
    last_name,
    LOWER(first_name || '.' || last_name || '@example.com') AS email
FROM customer;
```
2. A:
```sql
SELECT
    title,
    SPLIT_PART(title, ' ', 1) AS first_word
FROM film;
```
3. A:
```sql
SELECT
    title
FROM film
WHERE
    ARRAY_LENGTH(STRING_TO_ARRAY(title, ' '), 1) = 3;
```
</details>

## Practice Projects

Now that you've worked through the structured exercises, try these mini-projects that combine multiple SQL concepts:

### Project 1: Customer Analysis Dashboard

Create a comprehensive analysis of customer behavior including:
- Rental history over time
- Preferred film categories
- Payment patterns
- Lifetime value calculation

### Project 2: Inventory Optimization

Design queries to help optimize the DVD rental inventory:
- Identify high-demand films that need more copies
- Find films with low rental rates that could be removed
- Analyze turnover rates by category
- Calculate optimal pricing based on demand

### Project 3: Staff Performance Evaluation

Build a system to evaluate staff performance:
- Rental processing efficiency
- Revenue generation
- Customer satisfaction (based on return customers)
- Peak hour handling

## Next Steps

After completing these exercises, you can:
1. Modify the queries to explore different aspects of the data
2. Create your own complex queries combining multiple techniques
3. Try implementing these queries in a BI tool for visualization
4. Extend the database with additional tables and relationships

Happy learning!
