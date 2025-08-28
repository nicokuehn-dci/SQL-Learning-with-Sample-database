-- =====================================================================
-- 21. JSON AND ARRAY OPERATIONS
-- =====================================================================

-- Creating JSON data
SELECT 
    json_build_object(
        'customer_id', customer_id,
        'name', first_name || ' ' || last_name,
        'email', email,
        'active', active
    ) AS customer_json
FROM 
    customer
LIMIT 5;

-- Creating JSON arrays
SELECT 
    json_agg(
        json_build_object(
            'customer_id', customer_id,
            'name', first_name || ' ' || last_name
        )
    ) AS customers
FROM 
    customer
WHERE 
    customer_id < 5;

-- Extracting data from JSON using the -> operator (returns JSON)
WITH customer_json AS (
    SELECT 
        json_build_object(
            'customer_id', customer_id,
            'name', first_name || ' ' || last_name,
            'email', email,
            'address', json_build_object(
                'address_id', a.address_id,
                'street', a.address,
                'city', c.city,
                'country', co.country
            )
        ) AS data
    FROM 
        customer cu
        JOIN address a ON cu.address_id = a.address_id
        JOIN city c ON a.city_id = c.city_id
        JOIN country co ON c.country_id = co.country_id
    LIMIT 5
)
SELECT 
    data->'customer_id' AS customer_id,
    data->'name' AS name,
    data->'address'->'city' AS city
FROM 
    customer_json;

-- Extracting data from JSON using ->> operator (returns text)
WITH customer_json AS (
    SELECT 
        json_build_object(
            'customer_id', customer_id,
            'name', first_name || ' ' || last_name,
            'email', email,
            'address', json_build_object(
                'address_id', a.address_id,
                'street', a.address,
                'city', c.city,
                'country', co.country
            )
        ) AS data
    FROM 
        customer cu
        JOIN address a ON cu.address_id = a.address_id
        JOIN city c ON a.city_id = c.city_id
        JOIN country co ON c.country_id = co.country_id
    LIMIT 5
)
SELECT 
    (data->>'customer_id')::int AS customer_id,
    data->>'name' AS name,
    data->'address'->>'city' AS city
FROM 
    customer_json;

-- JSON path expressions with jsonb_path_query (PostgreSQL 12+)
WITH customer_json AS (
    SELECT 
        jsonb_build_object(
            'customer_id', customer_id,
            'name', first_name || ' ' || last_name,
            'email', email,
            'address', jsonb_build_object(
                'address_id', a.address_id,
                'street', a.address,
                'city', c.city,
                'country', co.country
            )
        ) AS data
    FROM 
        customer cu
        JOIN address a ON cu.address_id = a.address_id
        JOIN city c ON a.city_id = c.city_id
        JOIN country co ON c.country_id = co.country_id
    LIMIT 5
)
SELECT 
    jsonb_path_query(data, '$.customer_id') AS customer_id,
    jsonb_path_query(data, '$.name') AS name,
    jsonb_path_query(data, '$.address.city') AS city
FROM 
    customer_json;

-- Array examples
-- Convert string to array
SELECT 
    string_to_array('Action,Drama,Comedy', ',') AS genres_array;

-- Create an array from film categories
WITH film_categories AS (
    SELECT 
        f.film_id,
        f.title,
        array_agg(c.name ORDER BY c.name) AS categories
    FROM 
        film f
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
    GROUP BY 
        f.film_id, f.title
    LIMIT 10
)
SELECT 
    film_id,
    title,
    categories,
    array_length(categories, 1) AS category_count,
    categories[1] AS first_category
FROM 
    film_categories;

-- Array contains operator
WITH film_categories AS (
    SELECT 
        f.film_id,
        f.title,
        array_agg(c.name ORDER BY c.name) AS categories
    FROM 
        film f
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
    GROUP BY 
        f.film_id, f.title
)
SELECT 
    film_id,
    title,
    categories
FROM 
    film_categories
WHERE 
    categories @> ARRAY['Action']  -- Contains 'Action'
    AND categories @> ARRAY['Drama']  -- Also contains 'Drama'
LIMIT 5;

-- Array unnest (expand array elements into rows)
WITH film_categories AS (
    SELECT 
        f.film_id,
        f.title,
        array_agg(c.name ORDER BY c.name) AS categories
    FROM 
        film f
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
    GROUP BY 
        f.film_id, f.title
    LIMIT 5
)
SELECT 
    film_id,
    title,
    unnest(categories) AS category
FROM 
    film_categories;

-- Array operations
WITH film_categories AS (
    SELECT 
        f.film_id,
        f.title,
        array_agg(c.name ORDER BY c.name) AS categories
    FROM 
        film f
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
    GROUP BY 
        f.film_id, f.title
    LIMIT 10
)
SELECT 
    film_id,
    title,
    categories,
    array_prepend('New', categories) AS with_new_category,
    array_remove(categories, 'Action') AS without_action,
    array_to_string(categories, ', ') AS category_list
FROM 
    film_categories;
