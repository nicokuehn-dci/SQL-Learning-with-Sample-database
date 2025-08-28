-- =====================================================================
-- 11. ADVANCED JOINS
-- =====================================================================

-- INNER JOIN (standard join we've been using)
SELECT e.first_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- Creating a temporary department for demonstration
INSERT INTO departments (department_id, department_name, location) 
VALUES (4, 'Marketing', 'Chicago');

-- LEFT JOIN (keeps all employees even if they don't have a department)
SELECT e.first_name, d.department_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id;

-- RIGHT JOIN (keeps all departments even if they don't have employees)
SELECT e.first_name, d.department_name
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id;

-- FULL OUTER JOIN (keeps all records from both tables)
SELECT e.first_name, d.department_name
FROM employees e
FULL OUTER JOIN departments d ON e.department_id = d.department_id;

-- CROSS JOIN (cartesian product - all possible combinations)
-- Limited to just Engineering department for readability
SELECT e.first_name, d.department_name
FROM employees e
CROSS JOIN departments d
WHERE d.department_id = 2
LIMIT 10;

-- Self JOIN (joining a table to itself)
-- Creating a temporary table for demonstration
CREATE TABLE employee_relationships (
    employee_id INT REFERENCES employees(employee_id),
    manager_id INT REFERENCES employees(employee_id)
);

INSERT INTO employee_relationships VALUES
(101, 102), -- John's manager is Jane
(103, 102), -- Peter's manager is Jane
(104, 101), -- Mary's manager is John
(105, 102); -- Sarah's manager is Jane

-- Finding employees and their managers
SELECT 
    e.first_name AS employee_name,
    m.first_name AS manager_name
FROM employee_relationships er
JOIN employees e ON er.employee_id = e.employee_id
JOIN employees m ON er.manager_id = m.employee_id;
