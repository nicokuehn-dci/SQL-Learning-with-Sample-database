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
