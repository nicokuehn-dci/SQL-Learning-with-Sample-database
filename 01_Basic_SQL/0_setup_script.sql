-- =====================================================================
-- FULL SETUP SCRIPT - RUN THIS TO SET UP THE ENVIRONMENT
-- =====================================================================

-- This file contains all the commands from files 1 and 2 to set up the database environment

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
(104, 'Mary', 75000, 1),
(105, 'Sarah', 85000, 3);
