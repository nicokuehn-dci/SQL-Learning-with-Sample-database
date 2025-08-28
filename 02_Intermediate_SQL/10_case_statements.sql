-- =====================================================================
-- 10. CASE STATEMENTS AND CONDITIONAL LOGIC
-- =====================================================================

-- Basic CASE expression for salary categories
SELECT 
    first_name,
    salary,
    CASE 
        WHEN salary < 80000 THEN 'Entry Level'
        WHEN salary BETWEEN 80000 AND 100000 THEN 'Mid Level'
        WHEN salary > 100000 THEN 'Senior Level'
        ELSE 'Unknown'
    END AS salary_level
FROM employees
ORDER BY salary DESC;

-- CASE statement with department names
SELECT 
    e.first_name,
    CASE 
        WHEN d.department_name = 'Sales' THEN 'Sales Team'
        WHEN d.department_name = 'Engineering' THEN 'Tech Team'
        WHEN d.department_name = 'HR' THEN 'People Team'
        ELSE 'Other Department'
    END AS team_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id;

-- Using CASE in ORDER BY
SELECT first_name, department_id
FROM employees
ORDER BY 
    CASE 
        WHEN department_id = 2 THEN 1 -- Engineering first
        WHEN department_id = 1 THEN 2 -- Sales second
        WHEN department_id = 3 THEN 3 -- HR third
        ELSE 4
    END;
