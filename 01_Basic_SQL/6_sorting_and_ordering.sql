-- =====================================================================
-- 6. SORTING AND ORDERING
-- =====================================================================

-- Sorting by location: Finding employees from different cities sorted by location and salary
SELECT e.first_name, e.salary, d.department_name, d.location 
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY d.location, e.salary DESC;
