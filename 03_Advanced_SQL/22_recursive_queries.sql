-- =====================================================================
-- 22. RECURSIVE QUERIES
-- =====================================================================

-- Create a sample hierarchical table to demonstrate recursive queries
CREATE TABLE employee_hierarchy (
    employee_id SERIAL PRIMARY KEY,
    employee_name VARCHAR(100),
    manager_id INTEGER REFERENCES employee_hierarchy(employee_id),
    job_title VARCHAR(100),
    department VARCHAR(100)
);

-- Insert sample data
INSERT INTO employee_hierarchy (employee_id, employee_name, manager_id, job_title, department)
VALUES
    (1, 'John Smith', NULL, 'CEO', 'Executive'),
    (2, 'Mary Johnson', 1, 'CTO', 'Technology'),
    (3, 'Robert Williams', 1, 'CFO', 'Finance'),
    (4, 'James Brown', 2, 'Development Manager', 'Technology'),
    (5, 'Patricia Davis', 2, 'QA Manager', 'Technology'),
    (6, 'Linda Wilson', 3, 'Accounting Manager', 'Finance'),
    (7, 'Michael Miller', 4, 'Senior Developer', 'Technology'),
    (8, 'Elizabeth Moore', 4, 'Developer', 'Technology'),
    (9, 'William Taylor', 5, 'QA Engineer', 'Technology'),
    (10, 'David Anderson', 6, 'Accountant', 'Finance'),
    (11, 'Jennifer Thomas', 7, 'Junior Developer', 'Technology'),
    (12, 'Richard Jackson', 8, 'Junior Developer', 'Technology');

-- Basic recursive query to get all employees under a manager
WITH RECURSIVE employee_tree AS (
    -- Base case: Start with the CTO
    SELECT 
        employee_id, 
        employee_name, 
        manager_id, 
        job_title, 
        department,
        0 AS level,
        employee_name::TEXT AS path
    FROM 
        employee_hierarchy
    WHERE 
        employee_id = 2  -- CTO
    
    UNION ALL
    
    -- Recursive case: Join with employees who have the current employee as manager
    SELECT 
        e.employee_id, 
        e.employee_name, 
        e.manager_id, 
        e.job_title, 
        e.department,
        et.level + 1,
        et.path || ' > ' || e.employee_name
    FROM 
        employee_hierarchy e
        JOIN employee_tree et ON e.manager_id = et.employee_id
)
SELECT 
    level,
    LPAD('', level * 2, ' ') || employee_name AS employee,
    job_title,
    department,
    path
FROM 
    employee_tree
ORDER BY 
    path;

-- Find the path from an employee to the CEO (bottom-up)
WITH RECURSIVE path_to_ceo AS (
    -- Base case: Start with a specific employee
    SELECT 
        employee_id, 
        employee_name, 
        manager_id, 
        job_title,
        0 AS level,
        employee_name::TEXT AS path
    FROM 
        employee_hierarchy
    WHERE 
        employee_id = 11  -- Junior Developer under Senior Developer
    
    UNION ALL
    
    -- Recursive case: Join with the manager of the current employee
    SELECT 
        e.employee_id, 
        e.employee_name, 
        e.manager_id, 
        e.job_title,
        p.level + 1,
        p.path || ' > ' || e.employee_name
    FROM 
        employee_hierarchy e
        JOIN path_to_ceo p ON e.employee_id = p.manager_id
)
SELECT 
    level,
    LPAD('', level * 2, ' ') || employee_name AS employee,
    job_title,
    path
FROM 
    path_to_ceo
ORDER BY 
    level;

-- Count employees at each level in the hierarchy
WITH RECURSIVE org_levels AS (
    -- Base case: Start with the CEO (top level)
    SELECT 
        employee_id, 
        employee_name, 
        manager_id, 
        job_title, 
        0 AS level
    FROM 
        employee_hierarchy
    WHERE 
        manager_id IS NULL  -- CEO has no manager
    
    UNION ALL
    
    -- Recursive case: Join with employees who have the current employee as manager
    SELECT 
        e.employee_id, 
        e.employee_name, 
        e.manager_id, 
        e.job_title, 
        ol.level + 1
    FROM 
        employee_hierarchy e
        JOIN org_levels ol ON e.manager_id = ol.employee_id
)
SELECT 
    level,
    COUNT(*) AS employee_count
FROM 
    org_levels
GROUP BY 
    level
ORDER BY 
    level;

-- Find leaf nodes (employees who are not managers)
SELECT 
    e.employee_id, 
    e.employee_name, 
    e.job_title, 
    e.department
FROM 
    employee_hierarchy e
WHERE 
    NOT EXISTS (
        SELECT 1 
        FROM employee_hierarchy 
        WHERE manager_id = e.employee_id
    );

-- Find the depth of the organization
WITH RECURSIVE org_depth AS (
    -- Base case: Start with the CEO (top level)
    SELECT 
        employee_id, 
        employee_name, 
        manager_id, 
        0 AS depth
    FROM 
        employee_hierarchy
    WHERE 
        manager_id IS NULL  -- CEO has no manager
    
    UNION ALL
    
    -- Recursive case: Join with employees who have the current employee as manager
    SELECT 
        e.employee_id, 
        e.employee_name, 
        e.manager_id, 
        od.depth + 1
    FROM 
        employee_hierarchy e
        JOIN org_depth od ON e.manager_id = od.employee_id
)
SELECT MAX(depth) AS max_org_depth
FROM org_depth;

-- Recursive query with cycles detection (prevents infinite loops)
WITH RECURSIVE org_cycles AS (
    -- Base case: Start with all employees
    SELECT 
        employee_id, 
        employee_name, 
        manager_id,
        ARRAY[employee_id] AS path,
        FALSE AS is_cycle
    FROM 
        employee_hierarchy
    
    UNION ALL
    
    -- Recursive case: Join with managers
    SELECT 
        e.employee_id, 
        e.employee_name, 
        e.manager_id,
        oc.path || e.employee_id,
        e.employee_id = ANY(oc.path) -- Check if this employee ID is already in the path
    FROM 
        employee_hierarchy e
        JOIN org_cycles oc ON e.employee_id = oc.manager_id
    WHERE 
        NOT oc.is_cycle -- Stop recursion if a cycle is detected
)
SELECT 
    path,
    is_cycle
FROM 
    org_cycles
WHERE 
    is_cycle
LIMIT 5;

-- Drop the temporary table
DROP TABLE employee_hierarchy;
