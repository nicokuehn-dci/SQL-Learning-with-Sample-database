-- =====================================================================
-- 4. FILTERING WITH SUBQUERIES
-- =====================================================================

-- Subquery: Finding employees in the Sales department (one-line version)
SELECT first_name, salary FROM employees 
WHERE department_id = (SELECT department_id FROM departments WHERE department_name='Sales');

-- Subquery: Finding employees in the Sales department (formatted for readability)
SELECT first_name, salary 
FROM employees 
WHERE department_id = (SELECT department_id FROM departments WHERE department_name='Sales');

-- Subquery with IN: Finding employees in departments located in New York
SELECT first_name, salary FROM employees 
WHERE department_id IN (SELECT department_id FROM departments WHERE location = 'New York');
