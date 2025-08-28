-- =====================================================================
-- 15. DATABASE INDEXING & PERFORMANCE OPTIMIZATION
-- =====================================================================

-- Check existing indexes on a table
SELECT
    tablename,
    indexname,
    indexdef
FROM
    pg_indexes
WHERE
    tablename = 'film';

-- Create an index on the film title for faster searches
CREATE INDEX idx_film_title ON film(title);

-- Create a composite index on customer last_name and first_name
CREATE INDEX idx_customer_name ON customer(last_name, first_name);

-- Create an index on rental return_date (useful for finding unreturned films)
CREATE INDEX idx_rental_return_date ON rental(return_date);

-- Example of a query that would benefit from the film title index
EXPLAIN ANALYZE
SELECT *
FROM film
WHERE title LIKE 'A%';

-- Example of a query that would benefit from the customer name index
EXPLAIN ANALYZE
SELECT *
FROM customer
WHERE last_name = 'SMITH' AND first_name = 'MARY';

-- Find unreturned rentals (benefits from return_date index)
EXPLAIN ANALYZE
SELECT c.first_name, c.last_name, f.title
FROM rental r
JOIN customer c ON r.customer_id = c.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
WHERE r.return_date IS NULL;

-- Check table statistics
SELECT
    relname AS table_name,
    n_live_tup AS row_count,
    pg_size_pretty(pg_total_relation_size(relid)) AS total_size,
    pg_size_pretty(pg_relation_size(relid)) AS data_size,
    pg_size_pretty(pg_total_relation_size(relid) - pg_relation_size(relid)) AS external_size
FROM
    pg_stat_user_tables
ORDER BY
    n_live_tup DESC;

-- Identify slow queries (requires pg_stat_statements extension)
-- First enable the extension if not already enabled:
-- CREATE EXTENSION pg_stat_statements;

SELECT
    round(total_exec_time::numeric, 2) AS total_time,
    calls,
    round(mean_exec_time::numeric, 2) AS mean_time,
    round((100 * total_exec_time / sum(total_exec_time::numeric) OVER ())::numeric, 2) AS percentage_cpu,
    left(query, 100) AS query_preview
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 10;

-- Reset query statistics
-- SELECT pg_stat_statements_reset();

-- Analyze tables to update statistics for the query planner
ANALYZE film;
ANALYZE customer;
ANALYZE rental;
