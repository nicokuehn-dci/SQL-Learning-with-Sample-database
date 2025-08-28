-- =====================================================================
-- 12. WINDOW FUNCTIONS
-- =====================================================================

-- Basic window function to rank employees by salary
SELECT 
    first_name,
    salary,
    department_id,
    RANK() OVER (ORDER BY salary DESC) AS overall_salary_rank
FROM employees;

-- Partitioned window function to rank within departments
SELECT 
    first_name,
    salary,
    department_id,
    RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) AS dept_salary_rank
FROM employees;

-- Window function to calculate running total
SELECT 
    first_name,
    salary,
    SUM(salary) OVER (ORDER BY salary) AS running_total
FROM employees;

-- Using window functions for percentile calculations
SELECT 
    first_name,
    salary,
    NTILE(3) OVER (ORDER BY salary) AS salary_tertile
FROM employees;

-- Using window functions with frame clause
SELECT 
    first_name,
    salary,
    AVG(salary) OVER (ORDER BY salary ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING) AS local_avg
FROM employees;
