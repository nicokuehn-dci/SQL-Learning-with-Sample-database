-- =====================================================================
-- 8. DVD RENTAL DATABASE SPECIFIC QUERIES
-- =====================================================================

-- Listing all cities in the DVD Rental database (limited to 20 for readability)
SELECT city_id, city FROM city ORDER BY city LIMIT 20;

-- Counting the total number of cities
SELECT COUNT(*) FROM city;

-- Joining cities with their countries
SELECT city.city, country.country 
FROM city 
JOIN country ON city.country_id = country.country_id 
ORDER BY country.country, city.city 
LIMIT 20;
