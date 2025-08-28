-- =====================================================================
-- DVD RENTAL DATABASE QUERIES BY FUNCTION
-- =====================================================================

-- =====================================================================
-- 1. TABLE CREATION AND DATA DEFINITION (DDL)
-- =====================================================================

-- Creating the departments table
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL,
    location VARCHAR(50)
);

-- Creating the employees table with foreign key reference to departments
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    salary NUMERIC(10, 2),
    department_id INT REFERENCES departments(department_id)
);

-- =====================================================================
-- 2. DATA INSERTION (DML)
-- =====================================================================

-- Inserting data into departments table
INSERT INTO departments (department_id, department_name, location) VALUES
(1, 'Sales', 'New York'),
(2, 'Engineering', 'San Francisco'),
(3, 'HR', 'New York');

-- Inserting data into employees table
INSERT INTO employees (employee_id, first_name, salary, department_id) VALUES
(101, 'John', 80000, 1),
(102, 'Jane', 120000, 2),
(103, 'Peter', 95000, 2),
(104, 'Mary', 75000, 1);

-- Adding an employee to the HR department
INSERT INTO employees (employee_id, first_name, salary, department_id) VALUES
(105, 'Sarah', 85000, 3);

-- =====================================================================
-- 3. BASIC QUERIES
-- =====================================================================

-- Basic SELECT queries to verify data
SELECT * FROM departments;
SELECT * FROM employees;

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

-- =====================================================================
-- 6. SORTING AND ORDERING
-- =====================================================================

-- Sorting by location: Finding employees from different cities sorted by location and salary
SELECT e.first_name, e.salary, d.department_name, d.location 
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY d.location, e.salary DESC;

-- =====================================================================
-- 7. AGGREGATION AND GROUPING
-- =====================================================================

-- Grouping by location: Calculating total salary and employee count by location
SELECT d.location, SUM(e.salary) as total_salary, COUNT(e.employee_id) as employee_count
FROM employees e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.location
ORDER BY total_salary DESC;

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
