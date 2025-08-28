-- =====================================================================
-- 9. ADVANCED FILTERING AND CONDITIONS
-- =====================================================================

-- Using BETWEEN operator for range queries
SELECT first_name, salary 
FROM employees
WHERE salary BETWEEN 80000 AND 100000;

-- Using LIKE operator for pattern matching
SELECT first_name 
FROM employees
WHERE first_name LIKE 'J%'; -- Names starting with J

-- Using IN with a list of values
SELECT first_name, salary, department_id
FROM employees
WHERE department_id IN (1, 3); -- Sales and HR departments

-- Using multiple conditions with AND/OR
SELECT first_name, salary, department_id
FROM employees
WHERE (salary > 90000 OR department_id = 1)
AND first_name NOT LIKE 'P%';
