-- =====================================================================
-- 28. STRING FUNCTIONS AND TEXT PROCESSING
-- =====================================================================

-- Basic String Functions

-- String Length
SELECT 
    title,
    LENGTH(title) AS title_length
FROM 
    film
ORDER BY 
    title_length DESC
LIMIT 5;

-- Upper and Lower Case
SELECT 
    first_name,
    UPPER(first_name) AS upper_case,
    LOWER(first_name) AS lower_case
FROM 
    customer
LIMIT 5;

-- Proper Case (Capitalize First Letter)
SELECT 
    title,
    INITCAP(title) AS proper_case
FROM 
    film
WHERE 
    title = UPPER(title)
LIMIT 5;

-- String Concatenation
SELECT 
    first_name,
    last_name,
    first_name || ' ' || last_name AS full_name
FROM 
    customer
LIMIT 5;

-- Alternative concatenation with CONCAT function
SELECT 
    first_name,
    last_name,
    CONCAT(first_name, ' ', last_name) AS full_name
FROM 
    customer
LIMIT 5;

-- String Trimming

-- Create a temporary table for trimming examples
CREATE TEMP TABLE trim_examples (
    id SERIAL PRIMARY KEY,
    text_value VARCHAR(100)
);

INSERT INTO trim_examples (text_value) VALUES
    ('  leading spaces'),
    ('trailing spaces  '),
    ('  both sides  '),
    ('***asterisks***'),
    ('---dashes---');

-- Different trim options
SELECT 
    text_value,
    LTRIM(text_value) AS ltrim_result,
    RTRIM(text_value) AS rtrim_result,
    TRIM(text_value) AS trim_result,
    TRIM(LEADING ' ' FROM text_value) AS trim_leading,
    TRIM(TRAILING ' ' FROM text_value) AS trim_trailing,
    TRIM(BOTH '*' FROM text_value) AS trim_asterisks
FROM 
    trim_examples;

-- Substring Functions

-- SUBSTRING: Extract part of a string
SELECT 
    title,
    SUBSTRING(title FROM 1 FOR 5) AS first_five_chars
FROM 
    film
LIMIT 5;

-- SUBSTRING with different syntax
SELECT 
    title,
    SUBSTRING(title, 1, 5) AS first_five_chars,
    SUBSTRING(title, 6) AS after_fifth_char
FROM 
    film
LIMIT 5;

-- LEFT: Extract leftmost characters
SELECT 
    title,
    LEFT(title, 3) AS first_three_chars
FROM 
    film
LIMIT 5;

-- RIGHT: Extract rightmost characters
SELECT 
    title,
    RIGHT(title, 3) AS last_three_chars
FROM 
    film
LIMIT 5;

-- String Position and Search

-- POSITION: Find position of substring
SELECT 
    title,
    POSITION('A' IN title) AS position_of_A
FROM 
    film
WHERE 
    POSITION('A' IN title) > 0
LIMIT 5;

-- STRPOS: Alternative to POSITION
SELECT 
    title,
    STRPOS(title, 'A') AS position_of_A
FROM 
    film
WHERE 
    STRPOS(title, 'A') > 0
LIMIT 5;

-- String Replacement

-- REPLACE: Replace substring with another
SELECT 
    title,
    REPLACE(title, 'A', '_') AS replaced_title
FROM 
    film
WHERE 
    title LIKE '%A%'
LIMIT 5;

-- TRANSLATE: Replace multiple characters
SELECT 
    title,
    TRANSLATE(title, 'AEIOU', '12345') AS translated_title
FROM 
    film
LIMIT 5;

-- REGEXP_REPLACE: Replace using regular expressions
SELECT 
    title,
    REGEXP_REPLACE(title, '[0-9]', '#', 'g') AS no_numbers
FROM 
    film
WHERE 
    title ~ '[0-9]'
LIMIT 5;

-- Text Splitting and Array Functions

-- Split title into words
SELECT 
    title,
    STRING_TO_ARRAY(title, ' ') AS words
FROM 
    film
LIMIT 5;

-- Count words in title
SELECT 
    title,
    ARRAY_LENGTH(STRING_TO_ARRAY(title, ' '), 1) AS word_count
FROM 
    film
ORDER BY 
    word_count DESC
LIMIT 5;

-- Extract first word from title
SELECT 
    title,
    (STRING_TO_ARRAY(title, ' '))[1] AS first_word
FROM 
    film
LIMIT 5;

-- Join array elements back to string
SELECT 
    title,
    STRING_TO_ARRAY(title, ' ') AS words,
    ARRAY_TO_STRING(STRING_TO_ARRAY(title, ' '), '-') AS hyphenated_title
FROM 
    film
LIMIT 5;

-- String Padding

-- LPAD: Pad string on left
SELECT 
    first_name,
    LPAD(first_name, 10, '.') AS left_padded
FROM 
    customer
LIMIT 5;

-- RPAD: Pad string on right
SELECT 
    first_name,
    RPAD(first_name, 10, '.') AS right_padded
FROM 
    customer
LIMIT 5;

-- Pattern Matching and Regular Expressions

-- LIKE operator
SELECT 
    title
FROM 
    film
WHERE 
    title LIKE 'A%'
LIMIT 5;

-- SIMILAR TO operator (SQL standard regex)
SELECT 
    title
FROM 
    film
WHERE 
    title SIMILAR TO 'A%|B%'
LIMIT 5;

-- POSIX regular expressions with ~ operator
SELECT 
    title
FROM 
    film
WHERE 
    title ~ '^[AB]'
LIMIT 5;

-- Case-insensitive regex with ~*
SELECT 
    title
FROM 
    film
WHERE 
    title ~* '^a'
LIMIT 5;

-- REGEXP_MATCHES: Extract parts matching regex
SELECT 
    title,
    REGEXP_MATCHES(title, '([A-Z][a-z]+)', 'g') AS capitalized_words
FROM 
    film
LIMIT 5;

-- Practical String Function Examples

-- Create email addresses from names
SELECT 
    first_name,
    last_name,
    LOWER(first_name || '.' || last_name || '@example.com') AS email_address
FROM 
    customer
LIMIT 10;

-- Extract first and last name from a full name
WITH full_names AS (
    SELECT 
        customer_id,
        first_name || ' ' || last_name AS full_name
    FROM 
        customer
    LIMIT 10
)
SELECT 
    full_name,
    SPLIT_PART(full_name, ' ', 1) AS extracted_first_name,
    SPLIT_PART(full_name, ' ', 2) AS extracted_last_name
FROM 
    full_names;

-- Format phone numbers consistently
WITH phone_numbers AS (
    SELECT 
        address_id,
        phone
    FROM 
        address
    LIMIT 10
)
SELECT 
    phone,
    REGEXP_REPLACE(phone, '[^0-9]', '', 'g') AS digits_only,
    REGEXP_REPLACE(phone, '.*([0-9]{3}).*([0-9]{3}).*([0-9]{4}).*', '(\1) \2-\3') AS formatted_phone
FROM 
    phone_numbers;

-- Create slug URLs from title
SELECT 
    title,
    LOWER(REGEXP_REPLACE(title, '[^a-zA-Z0-9]+', '-', 'g')) AS slug
FROM 
    film
LIMIT 10;

-- Text Statistics for Descriptions

-- Word count statistics
SELECT 
    MIN(ARRAY_LENGTH(STRING_TO_ARRAY(description, ' '), 1)) AS min_words,
    MAX(ARRAY_LENGTH(STRING_TO_ARRAY(description, ' '), 1)) AS max_words,
    ROUND(AVG(ARRAY_LENGTH(STRING_TO_ARRAY(description, ' '), 1)), 2) AS avg_words
FROM 
    film;

-- Description length statistics
SELECT 
    MIN(LENGTH(description)) AS min_length,
    MAX(LENGTH(description)) AS max_length,
    ROUND(AVG(LENGTH(description)), 2) AS avg_length
FROM 
    film;

-- Find films with longest words in description
WITH word_lengths AS (
    SELECT 
        film_id, 
        title,
        description,
        MAX(LENGTH(word)) AS max_word_length
    FROM 
        film,
        UNNEST(STRING_TO_ARRAY(REGEXP_REPLACE(description, '[^a-zA-Z0-9 ]', '', 'g'), ' ')) AS word
    GROUP BY 
        film_id, title, description
)
SELECT 
    title,
    description,
    max_word_length
FROM 
    word_lengths
ORDER BY 
    max_word_length DESC
LIMIT 5;

-- Clean up the temporary table
DROP TABLE IF EXISTS trim_examples;
