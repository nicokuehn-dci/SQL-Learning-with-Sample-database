-- =====================================================================
-- 27. MATHEMATICAL FUNCTIONS AND OPERATIONS
-- =====================================================================

-- Basic Math Functions

-- ROUND: Round numbers to nearest integer or specified decimal places
SELECT 
    ROUND(42.315) AS round_to_integer,         -- 42
    ROUND(42.315, 1) AS round_one_decimal,     -- 42.3
    ROUND(42.315, 2) AS round_two_decimals,    -- 42.32
    ROUND(42.9999, 2) AS round_up_example;     -- 43.00

-- CEIL: Round up to nearest integer
SELECT 
    CEIL(42.01) AS ceil_example_1,    -- 43
    CEIL(42.99) AS ceil_example_2,    -- 43
    CEIL(-42.01) AS ceil_negative;    -- -42

-- FLOOR: Round down to nearest integer
SELECT 
    FLOOR(42.01) AS floor_example_1,   -- 42
    FLOOR(42.99) AS floor_example_2,   -- 42
    FLOOR(-42.01) AS floor_negative;   -- -43

-- TRUNC: Truncate to specified decimal places (removes decimal places without rounding)
SELECT 
    TRUNC(42.315, 1) AS trunc_one_decimal,     -- 42.3
    TRUNC(42.999, 1) AS trunc_example_2,       -- 42.9
    TRUNC(42.999) AS trunc_to_integer;         -- 42

-- ABS: Absolute value
SELECT 
    ABS(42.5) AS abs_positive,    -- 42.5
    ABS(-42.5) AS abs_negative;   -- 42.5

-- SIGN: Sign of number (-1, 0, 1)
SELECT 
    SIGN(42) AS sign_positive,     -- 1
    SIGN(-42) AS sign_negative,    -- -1
    SIGN(0) AS sign_zero;          -- 0

-- Exponents and Roots

-- POWER: Raise to power
SELECT 
    POWER(2, 3) AS two_cubed,          -- 8
    POWER(9, 0.5) AS square_root_9;    -- 3

-- SQRT: Square root
SELECT 
    SQRT(16) AS sqrt_16,    -- 4
    SQRT(2) AS sqrt_2;      -- ~1.4142

-- CBRT: Cube root
SELECT 
    CBRT(27) AS cube_root_27,    -- 3
    CBRT(-27) AS cube_root_neg;  -- -3

-- EXP: Exponential (e^x)
SELECT 
    EXP(1) AS e,            -- ~2.71828
    EXP(2) AS e_squared;    -- ~7.38906

-- LN: Natural logarithm
SELECT 
    LN(2.718) AS ln_near_e,    -- ~1
    LN(7.389) AS ln_near_2;    -- ~2

-- LOG: Logarithm base 10
SELECT 
    LOG(100) AS log_100,    -- 2
    LOG(1000) AS log_1000;  -- 3

-- LOG base b of x: LOG(x) / LOG(b)
SELECT 
    LOG(8) / LOG(2) AS log_base_2_of_8;  -- 3 (2^3 = 8)

-- Trigonometric Functions

-- Degrees to radians conversion
SELECT 
    RADIANS(0) AS zero_degrees,     -- 0
    RADIANS(90) AS ninety_degrees,  -- ~1.5708
    RADIANS(180) AS half_circle,    -- ~3.14159
    RADIANS(360) AS full_circle;    -- ~6.28319

-- Radians to degrees conversion
SELECT 
    DEGREES(0) AS zero_radians,              -- 0
    DEGREES(3.14159) AS pi_radians,          -- ~180
    DEGREES(1.5708) AS half_pi_radians;      -- ~90

-- SIN, COS, TAN (arguments in radians)
SELECT 
    SIN(RADIANS(30)) AS sin_30_degrees,    -- 0.5
    COS(RADIANS(60)) AS cos_60_degrees,    -- 0.5
    TAN(RADIANS(45)) AS tan_45_degrees;    -- 1

-- ASIN, ACOS, ATAN (return values in radians)
SELECT 
    DEGREES(ASIN(0.5)) AS arcsin_half,     -- 30
    DEGREES(ACOS(0.5)) AS arccos_half,     -- 60
    DEGREES(ATAN(1)) AS arctan_one;        -- 45

-- Advanced Math Functions

-- PI: Pi constant
SELECT 
    PI() AS pi_value;    -- ~3.14159

-- Random Number Generation
SELECT 
    RANDOM() AS random_0_to_1,                      -- 0 to 1
    RANDOM() * 100 AS random_0_to_100,              -- 0 to 100
    FLOOR(RANDOM() * 10) + 1 AS random_1_to_10;     -- 1 to 10

-- WIDTH_BUCKET: Divide range into equal buckets and assign bucket number
SELECT 
    WIDTH_BUCKET(5.35, 0, 10, 5) AS bucket_number;  -- 3 (divide 0-10 into 5 buckets, 5.35 falls in bucket 3)

-- DIV: Integer division
SELECT 
    42 / 5 AS division_result,      -- 8.4
    42 DIV 5 AS div_result;         -- 8 (integer division)

-- MOD: Modulo (remainder)
SELECT 
    MOD(42, 5) AS mod_result_1,     -- 2
    42 % 5 AS mod_result_2;         -- 2

-- SCALE: Get number of decimal digits
SELECT 
    SCALE(42.315) AS scale_example;  -- 3 (three decimal places)

-- TRIM_SCALE: Remove trailing zeros
SELECT 
    TRIM_SCALE(42.3100) AS trim_scale_example;  -- 42.31

-- Mathematical Operations on Tables

-- Basic calculations on DVD rental data
SELECT 
    'Average rental price' AS description,
    MIN(rental_rate) AS minimum,
    MAX(rental_rate) AS maximum,
    ROUND(AVG(rental_rate), 2) AS average,
    ROUND(STDDEV(rental_rate), 4) AS std_deviation,
    ROUND(VARIANCE(rental_rate), 4) AS variance
FROM 
    film;

-- Calculate ratio between rental rate and replacement cost
SELECT 
    film_id,
    title,
    rental_rate,
    replacement_cost,
    ROUND(rental_rate / replacement_cost * 100, 2) AS rental_percentage,
    ROUND(replacement_cost / rental_rate, 1) AS rentals_to_breakeven
FROM 
    film
ORDER BY 
    rental_percentage DESC
LIMIT 10;

-- Calculate rental statistics by category
SELECT 
    c.name AS category,
    COUNT(*) AS film_count,
    ROUND(AVG(f.rental_rate), 2) AS avg_rental_rate,
    ROUND(AVG(f.replacement_cost), 2) AS avg_replacement_cost,
    ROUND(STDDEV(f.rental_rate), 2) AS stddev_rental_rate,
    ROUND(SUM(f.replacement_cost), 2) AS total_inventory_value
FROM 
    film f
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
GROUP BY 
    c.name
ORDER BY 
    avg_rental_rate DESC;

-- Generate a histogram of film lengths
WITH film_length_buckets AS (
    SELECT 
        WIDTH_BUCKET(length, 0, 200, 10) AS bucket,
        COUNT(*) AS film_count
    FROM 
        film
    GROUP BY 
        bucket
    ORDER BY 
        bucket
)
SELECT 
    (bucket - 1) * 20 || '-' || bucket * 20 || ' minutes' AS length_range,
    film_count,
    REPEAT('█', GREATEST(1, film_count / 10)) AS histogram
FROM 
    film_length_buckets;

-- Calculate percentage of total revenue by film rating
WITH payment_by_rating AS (
    SELECT 
        f.rating,
        SUM(p.amount) AS total_amount
    FROM 
        payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
    GROUP BY 
        f.rating
),
total_revenue AS (
    SELECT SUM(total_amount) AS grand_total FROM payment_by_rating
)
SELECT 
    rating,
    ROUND(total_amount, 2) AS revenue,
    ROUND(total_amount * 100.0 / (SELECT grand_total FROM total_revenue), 2) AS percentage
FROM 
    payment_by_rating
ORDER BY 
    total_amount DESC;

-- Use math functions to analyze rental duration
SELECT 
    ROUND(AVG(EXTRACT(DAY FROM return_date - rental_date)), 2) AS avg_rental_days,
    ROUND(STDDEV(EXTRACT(DAY FROM return_date - rental_date)), 2) AS stddev_days,
    MIN(EXTRACT(DAY FROM return_date - rental_date)) AS min_days,
    MAX(EXTRACT(DAY FROM return_date - rental_date)) AS max_days,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(DAY FROM return_date - rental_date)) AS median_days
FROM 
    rental
WHERE 
    return_date IS NOT NULL;

-- Calculate payment statistics by month
SELECT 
    EXTRACT(YEAR FROM payment_date) AS year,
    EXTRACT(MONTH FROM payment_date) AS month,
    TO_CHAR(payment_date, 'Month') AS month_name,
    COUNT(*) AS payment_count,
    ROUND(SUM(amount), 2) AS total_amount,
    ROUND(AVG(amount), 2) AS avg_payment,
    ROUND(STDDEV(amount), 2) AS stddev_payment,
    MIN(amount) AS min_payment,
    MAX(amount) AS max_payment
FROM 
    payment
GROUP BY 
    year, month, month_name
ORDER BY 
    year, month;
