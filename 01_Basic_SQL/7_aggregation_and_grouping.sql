-- =====================================================================
-- 7. AGGREGATION AND GROUPING
-- =====================================================================

-- Grouping by location: Calculating total salary and employee count by location
SELECT d.location, SUM(e.salary) as total_salary, COUNT(e.employee_id) as employee_count
FROM employees e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.location
ORDER BY total_salary DESC;
