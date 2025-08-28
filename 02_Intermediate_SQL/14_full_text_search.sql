-- =====================================================================
-- 14. FULL-TEXT SEARCH
-- =====================================================================

-- Basic text search using LIKE operator (case-insensitive)
SELECT title, description
FROM film
WHERE description ILIKE '%drama%'
ORDER BY title;

-- Using PostgreSQL's full-text search capability
-- Create a tsvector column (can be added as an actual column for better performance)
SELECT title, description, 
       to_tsvector('english', description) AS document
FROM film
LIMIT 5;

-- Simple full-text search using to_tsquery
SELECT title, description
FROM film
WHERE to_tsvector('english', description) @@ to_tsquery('english', 'drama')
ORDER BY title;

-- Ranking search results
SELECT title, description,
       ts_rank(to_tsvector('english', description), 
               to_tsquery('english', 'drama')) AS rank
FROM film
WHERE to_tsvector('english', description) @@ to_tsquery('english', 'drama')
ORDER BY rank DESC
LIMIT 10;

-- Using lexemes and operators in full-text search
-- & (AND), | (OR), ! (NOT)
SELECT title, description
FROM film
WHERE to_tsvector('english', description) @@ to_tsquery('english', 'drama & action')
ORDER BY title;

-- Using proximity search with <-> operator
SELECT title, description
FROM film
WHERE to_tsvector('english', description) @@ to_tsquery('english', 'drama <-> action')
ORDER BY title;

-- Full-text search on multiple columns
SELECT title, description
FROM film
WHERE to_tsvector('english', title || ' ' || description) @@ 
      to_tsquery('english', 'drama | action')
ORDER BY title;

-- Create a GIN index for better full-text search performance
-- This would be useful in a real application
-- CREATE INDEX film_text_idx ON film USING gin(to_tsvector('english', description));

-- Using ts_headline to highlight search matches
SELECT title,
       ts_headline('english', description, to_tsquery('english', 'drama'),
                  'StartSel=<b>, StopSel=</b>, MaxWords=50, MinWords=10')
FROM film
WHERE to_tsvector('english', description) @@ to_tsquery('english', 'drama')
LIMIT 5;
