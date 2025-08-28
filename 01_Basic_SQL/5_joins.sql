-- =====================================================================
-- 5. JOINS
-- =====================================================================

-- JOIN query: Finding employees in both Sales and HR departments using IN operator
SELECT e.first_name, e.salary, d.department_name 
FROM employees e
JOIN departments d ON e.department_id = d.department_id
WHERE d.department_name IN ('Sales', 'HR')
ORDER BY d.department_name, e.salary DESC;

-- JOIN query: Finding employees in both Sales and HR departments using OR operator
SELECT e.first_name, e.salary, d.department_name 
FROM employees e
JOIN departments d ON e.department_id = d.department_id
WHERE d.department_name = 'Sales' OR d.department_name = 'HR'
ORDER BY d.department_name, e.salary DESC;

-- JOIN query: Showing all employees and their departments
SELECT e.first_name, e.salary, d.department_name 
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY d.department_name;
