-- =====================================================================
-- 18. TRANSACTIONS AND CONCURRENCY
-- =====================================================================

-- Basic transaction example
BEGIN;
UPDATE customer 
SET active = 0 
WHERE customer_id = 1;

UPDATE rental
SET return_date = NOW()
WHERE customer_id = 1 
AND return_date IS NULL;

COMMIT;

-- Transaction with rollback on error
BEGIN;

-- Add $10 late fee payment
INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
VALUES (2, 1, 10, 10.00, NOW());

-- But wait, the customer already returned the film, so we'll roll back
ROLLBACK;

-- Using savepoints
BEGIN;

UPDATE inventory
SET last_update = NOW()
WHERE inventory_id = 1;

SAVEPOINT inventory_update;

-- Try to update a rental
UPDATE rental
SET return_date = NOW()
WHERE inventory_id = 1 
AND return_date IS NULL;

-- Oops, no active rental found, rollback to the savepoint
ROLLBACK TO inventory_update;

-- But keep the inventory update
COMMIT;

-- Handling deadlocks
BEGIN;
SET deadlock_timeout = 1000; -- 1 second timeout
SET lock_timeout = 3000; -- 3 second timeout

UPDATE film
SET rental_rate = rental_rate * 1.1
WHERE film_id = 1;

-- If another transaction is updating the same film, this might deadlock
-- With these settings, PostgreSQL will detect and resolve the deadlock

COMMIT;

-- Example of using transaction isolation levels
-- Read Committed (default)
BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT * FROM film WHERE film_id = 1;
COMMIT;

-- Repeatable Read
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT * FROM film WHERE film_id = 1;
-- This will see the same data even if another transaction commits changes
COMMIT;

-- Serializable
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT * FROM film WHERE film_id = 1;
-- Most strict isolation level, protects from all concurrency anomalies
COMMIT;

-- Advisory locks for application-level locking
-- Acquire an advisory lock
SELECT pg_advisory_lock(123);

-- Do some work that requires exclusive access
-- ...

-- Release the advisory lock
SELECT pg_advisory_unlock(123);

-- Non-blocking advisory lock attempt
SELECT pg_try_advisory_lock(123) AS lock_acquired;

-- Example function using transaction for a film rental process
CREATE OR REPLACE PROCEDURE rent_film_with_transaction(
    p_customer_id INTEGER,
    p_film_id INTEGER,
    p_staff_id INTEGER,
    p_payment_amount NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_inventory_id INTEGER;
    v_rental_id INTEGER;
BEGIN
    -- Start transaction
    BEGIN
        -- Find available inventory
        SELECT inventory_id INTO v_inventory_id
        FROM inventory
        WHERE film_id = p_film_id
        AND inventory_id NOT IN (
            SELECT inventory_id 
            FROM rental 
            WHERE return_date IS NULL
        )
        LIMIT 1
        FOR UPDATE; -- Lock this row
        
        IF v_inventory_id IS NULL THEN
            RAISE EXCEPTION 'No available copies of this film';
        END IF;
        
        -- Create rental record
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
        )
        RETURNING rental_id INTO v_rental_id;
        
        -- Create payment record
        INSERT INTO payment (
            customer_id,
            staff_id,
            rental_id,
            amount,
            payment_date
        )
        VALUES (
            p_customer_id,
            p_staff_id,
            v_rental_id,
            p_payment_amount,
            NOW()
        );
        
        -- If we get here without errors, the transaction will commit
        EXCEPTION WHEN OTHERS THEN
            -- Any error will rollback the entire transaction
            RAISE;
    END;
END;
$$;
