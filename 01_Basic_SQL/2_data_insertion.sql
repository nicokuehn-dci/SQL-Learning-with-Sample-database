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
