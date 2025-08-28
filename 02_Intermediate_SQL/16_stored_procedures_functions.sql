-- =====================================================================
-- 16. STORED PROCEDURES AND FUNCTIONS
-- =====================================================================

-- Create a function to calculate late fees
CREATE OR REPLACE FUNCTION calculate_late_fee(
    p_rental_id INTEGER
)
RETURNS NUMERIC AS $$
DECLARE
    v_rental_duration INTEGER;
    v_actual_duration INTEGER;
    v_rental_rate NUMERIC;
    v_late_fee NUMERIC := 0;
BEGIN
    -- Get rental information
    SELECT 
        f.rental_duration,
        EXTRACT(DAY FROM (r.return_date - r.rental_date)),
        f.rental_rate
    INTO
        v_rental_duration,
        v_actual_duration,
        v_rental_rate
    FROM rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN film f ON i.film_id = f.film_id
    WHERE r.rental_id = p_rental_id;
    
    -- Calculate late fee if applicable
    IF v_actual_duration > v_rental_duration THEN
        v_late_fee := (v_actual_duration - v_rental_duration) * (v_rental_rate * 0.1);
    END IF;
    
    RETURN v_late_fee;
END;
$$ LANGUAGE plpgsql;

-- Example usage of the late fee function
SELECT 
    r.rental_id,
    c.first_name || ' ' || c.last_name AS customer,
    f.title,
    r.rental_date,
    r.return_date,
    calculate_late_fee(r.rental_id) AS late_fee
FROM rental r
JOIN customer c ON r.customer_id = c.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
WHERE r.return_date IS NOT NULL
ORDER BY late_fee DESC
LIMIT 10;

-- Create a stored procedure to rent a film
CREATE OR REPLACE PROCEDURE rent_film(
    p_customer_id INTEGER,
    p_film_id INTEGER,
    p_staff_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_inventory_id INTEGER;
BEGIN
    -- Find an available inventory item for this film
    SELECT inventory_id INTO v_inventory_id
    FROM inventory
    WHERE film_id = p_film_id
    AND inventory_id NOT IN (
        SELECT inventory_id 
        FROM rental 
        WHERE return_date IS NULL
    )
    LIMIT 1;
    
    IF v_inventory_id IS NULL THEN
        RAISE EXCEPTION 'No available copies of this film';
    END IF;
    
    -- Insert new rental
    INSERT INTO rental (
        rental_date, 
        inventory_id, 
        customer_id, 
        staff_id
    )
    VALUES (
        NOW(), 
        v_inventory_id, 
        p_customer_id, 
        p_staff_id
    );
    
    COMMIT;
END;
$$;

-- Example usage of the rent_film procedure
-- CALL rent_film(1, 1, 1);

-- Create a function to get film recommendations for a customer
CREATE OR REPLACE FUNCTION get_film_recommendations(
    p_customer_id INTEGER,
    p_limit INTEGER DEFAULT 5
)
RETURNS TABLE (
    film_id INTEGER,
    title VARCHAR,
    category_name VARCHAR,
    similarity NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    WITH customer_categories AS (
        -- Categories the customer has rented from
        SELECT 
            fc.category_id,
            COUNT(*) AS rental_count
        FROM rental r
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        WHERE r.customer_id = p_customer_id
        GROUP BY fc.category_id
    ),
    customer_actors AS (
        -- Actors in films the customer has rented
        SELECT 
            fa.actor_id,
            COUNT(*) AS appearance_count
        FROM rental r
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_actor fa ON f.film_id = fa.film_id
        WHERE r.customer_id = p_customer_id
        GROUP BY fa.actor_id
    ),
    rented_films AS (
        -- Films already rented by the customer
        SELECT DISTINCT i.film_id
        FROM rental r
        JOIN inventory i ON r.inventory_id = i.inventory_id
        WHERE r.customer_id = p_customer_id
    ),
    scored_films AS (
        -- Score films based on category and actor similarity
        SELECT 
            f.film_id,
            f.title,
            c.name AS category_name,
            (
                -- Category score (0-50)
                COALESCE((
                    SELECT 50 * rental_count / (SELECT MAX(rental_count) FROM customer_categories)
                    FROM customer_categories
                    WHERE category_id = fc.category_id
                ), 0) +
                -- Actor score (0-50)
                COALESCE((
                    SELECT 50 * SUM(appearance_count) / (SELECT MAX(appearance_count) FROM customer_actors)
                    FROM film_actor fa2
                    JOIN customer_actors ca ON fa2.actor_id = ca.actor_id
                    WHERE fa2.film_id = f.film_id
                ), 0)
            ) AS similarity
        FROM film f
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
        WHERE f.film_id NOT IN (SELECT film_id FROM rented_films)
    )
    SELECT 
        film_id,
        title,
        category_name,
        similarity
    FROM scored_films
    ORDER BY similarity DESC
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql;

-- Example usage of the film recommendation function
SELECT * FROM get_film_recommendations(1, 10);
