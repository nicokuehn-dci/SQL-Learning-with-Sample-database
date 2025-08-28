-- =====================================================================
-- 19. DATA MODIFICATION AND CONSTRAINTS
-- =====================================================================

-- Basic INSERT statement
INSERT INTO category (name, last_update)
VALUES ('Documentary', NOW());

-- INSERT with RETURNING clause to get generated values
INSERT INTO category (name, last_update)
VALUES ('Indie', NOW())
RETURNING category_id, name;

-- INSERT multiple rows at once
INSERT INTO language (name, last_update)
VALUES 
    ('German', NOW()),
    ('French', NOW()),
    ('Spanish', NOW())
RETURNING language_id, name;

-- INSERT from SELECT (copy data from one table to another)
-- Create a table to demonstrate this
CREATE TABLE top_actors (
    actor_id INTEGER PRIMARY KEY,
    first_name VARCHAR(45),
    last_name VARCHAR(45),
    film_count INTEGER
);

-- Insert from select
INSERT INTO top_actors (actor_id, first_name, last_name, film_count)
SELECT 
    a.actor_id, 
    a.first_name, 
    a.last_name,
    COUNT(*) as film_count
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name
HAVING COUNT(*) > 30
ORDER BY film_count DESC;

-- UPDATE statements
-- Basic UPDATE
UPDATE top_actors
SET first_name = UPPER(first_name)
WHERE film_count > 35;

-- UPDATE with calculation
UPDATE top_actors
SET film_count = film_count + 1
WHERE actor_id = 1;

-- UPDATE with JOIN-like syntax
UPDATE top_actors ta
SET film_count = subquery.new_count
FROM (
    SELECT actor_id, COUNT(*) as new_count
    FROM film_actor
    GROUP BY actor_id
) AS subquery
WHERE ta.actor_id = subquery.actor_id;

-- UPDATE with RETURNING clause
UPDATE top_actors
SET first_name = INITCAP(first_name)
WHERE film_count > 35
RETURNING actor_id, first_name, last_name, film_count;

-- DELETE statements
-- Basic DELETE
DELETE FROM top_actors
WHERE film_count < 32;

-- DELETE with subquery
DELETE FROM top_actors
WHERE actor_id IN (
    SELECT actor_id
    FROM film_actor
    GROUP BY actor_id
    HAVING COUNT(*) < 32
);

-- DELETE with RETURNING clause
DELETE FROM top_actors
WHERE film_count < 33
RETURNING *;

-- TRUNCATE (faster than DELETE but removes all rows)
TRUNCATE TABLE top_actors;

-- DROP the table when done
DROP TABLE top_actors;

-- Constraints examples
-- Create a table with various constraints
CREATE TABLE film_review (
    review_id SERIAL PRIMARY KEY,
    film_id INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    rating INTEGER CHECK (rating BETWEEN 1 AND 5),
    review_text TEXT NOT NULL,
    review_date TIMESTAMP DEFAULT NOW(),
    UNIQUE (film_id, customer_id)  -- One review per film per customer
);

-- Insert data with constraints
INSERT INTO film_review (film_id, customer_id, rating, review_text)
VALUES
    (1, 1, 5, 'Excellent film!'),
    (2, 1, 3, 'Average movie, nothing special'),
    (1, 2, 4, 'Very good film, would watch again');

-- This would fail due to the CHECK constraint
-- INSERT INTO film_review (film_id, customer_id, rating, review_text)
-- VALUES (3, 3, 6, 'Too high rating');

-- This would fail due to the UNIQUE constraint
-- INSERT INTO film_review (film_id, customer_id, rating, review_text)
-- VALUES (1, 1, 4, 'Second review for the same film');

-- Creating a trigger for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_last_update_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.last_update = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_film_review_timestamp
BEFORE UPDATE ON film_review
FOR EACH ROW
EXECUTE FUNCTION update_last_update_column();

-- Add the column first
ALTER TABLE film_review ADD COLUMN last_update TIMESTAMP DEFAULT NOW();

-- This would trigger the automatic timestamp update
UPDATE film_review
SET review_text = 'Updated excellent review!'
WHERE review_id = 1;
