-- =====================================================================
-- 13. COMMON TABLE EXPRESSIONS (CTEs)
-- =====================================================================

-- Basic CTE example
WITH HighPaidEmployees AS (
    SELECT first_name, salary, department_id
    FROM employees
    WHERE salary > 90000
)
SELECT h.first_name, h.salary, d.department_name
FROM HighPaidEmployees h
JOIN departments d ON h.department_id = d.department_id;

-- Multiple CTEs in one query
WITH 
    DeptAvgSalary AS (
        SELECT department_id, AVG(salary) as avg_salary
        FROM employees
        GROUP BY department_id
    ),
    EmployeesAboveAvg AS (
        SELECT e.first_name, e.salary, e.department_id
        FROM employees e
        JOIN DeptAvgSalary d ON e.department_id = d.department_id
        WHERE e.salary > d.avg_salary
    )
SELECT e.first_name, e.salary, d.department_name, a.avg_salary
FROM EmployeesAboveAvg e
JOIN departments d ON e.department_id = d.department_id
JOIN DeptAvgSalary a ON e.department_id = a.department_id;

-- Recursive CTE (for hierarchical data)
-- Using the employee_relationships table from earlier

WITH RECURSIVE EmployeeHierarchy AS (
    -- Base case: Jane is the top manager (employee_id 102)
    SELECT er.employee_id, er.manager_id, e.first_name, 1 AS level
    FROM employee_relationships er
    JOIN employees e ON er.employee_id = e.employee_id
    WHERE er.manager_id = 102
    
    UNION ALL
    
    -- Recursive case: employees managed by someone in our hierarchy
    SELECT er.employee_id, er.manager_id, e.first_name, eh.level + 1
    FROM employee_relationships er
    JOIN employees e ON er.employee_id = e.employee_id
    JOIN EmployeeHierarchy eh ON er.manager_id = eh.employee_id
)
SELECT 
    employee_id,
    first_name,
    level,
    REPEAT('    ', level - 1) || first_name AS hierarchy
FROM EmployeeHierarchy
ORDER BY level, first_name;
