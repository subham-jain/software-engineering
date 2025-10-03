-- =====================================================
-- ADVANCED SQL FOR SOFTWARE ENGINEERS
-- =====================================================

-- This file builds upon the basics and covers advanced concepts
-- Make sure to run 01_SQLBasics.sql first to create the database and tables

USE company_db;

-- 1. WINDOW FUNCTIONS
-- =====================================================

-- ROW_NUMBER() - Assign sequential numbers to rows
SELECT 
    first_name,
    last_name,
    salary,
    department_id,
    ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) as salary_rank_in_dept
FROM employees;

-- RANK() - Rank with gaps for ties
SELECT 
    first_name,
    last_name,
    salary,
    RANK() OVER (ORDER BY salary DESC) as salary_rank
FROM employees;

-- DENSE_RANK() - Rank without gaps for ties
SELECT 
    first_name,
    last_name,
    salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) as salary_dense_rank
FROM employees;

-- LAG() and LEAD() - Access previous/next row values
SELECT 
    first_name,
    last_name,
    hire_date,
    LAG(hire_date) OVER (ORDER BY hire_date) as previous_hire_date,
    LEAD(hire_date) OVER (ORDER BY hire_date) as next_hire_date,
    DATEDIFF(hire_date, LAG(hire_date) OVER (ORDER BY hire_date)) as days_since_previous_hire
FROM employees;

-- Running totals and moving averages
SELECT 
    first_name,
    last_name,
    salary,
    SUM(salary) OVER (ORDER BY hire_date) as running_total_salary,
    AVG(salary) OVER (ORDER BY hire_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) as moving_avg_3_months
FROM employees;

-- 2. COMMON TABLE EXPRESSIONS (CTEs)
-- =====================================================

-- Simple CTE for readability
WITH high_salary_employees AS (
    SELECT * FROM employees WHERE salary > 80000
)
SELECT 
    h.first_name,
    h.last_name,
    h.salary,
    d.name as department
FROM high_salary_employees h
JOIN departments d ON h.department_id = d.id;

-- Recursive CTE for hierarchical data (employee hierarchy)
WITH RECURSIVE employee_hierarchy AS (
    -- Base case: employees with no manager (top level)
    SELECT 
        id, 
        first_name, 
        last_name, 
        manager_id, 
        0 as level,
        CAST(CONCAT(first_name, ' ', last_name) AS CHAR(1000)) as hierarchy_path
    FROM employees 
    WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive case: employees with managers
    SELECT 
        e.id, 
        e.first_name, 
        e.last_name, 
        e.manager_id, 
        eh.level + 1,
        CAST(CONCAT(eh.hierarchy_path, ' -> ', e.first_name, ' ', e.last_name) AS CHAR(1000))
    FROM employees e
    JOIN employee_hierarchy eh ON e.manager_id = eh.id
    WHERE eh.level < 5  -- Prevent infinite recursion
)
SELECT 
    level,
    first_name,
    last_name,
    hierarchy_path
FROM employee_hierarchy
ORDER BY level, first_name;

-- Multiple CTEs in one query
WITH 
department_stats AS (
    SELECT 
        department_id,
        COUNT(*) as employee_count,
        AVG(salary) as avg_salary,
        SUM(salary) as total_salary
    FROM employees
    GROUP BY department_id
),
project_stats AS (
    SELECT 
        department_id,
        COUNT(*) as project_count,
        SUM(budget) as total_budget
    FROM projects
    GROUP BY department_id
)
SELECT 
    d.name as department,
    ds.employee_count,
    ds.avg_salary,
    ds.total_salary,
    ps.project_count,
    ps.total_budget,
    ds.total_salary / ps.total_budget as salary_to_budget_ratio
FROM departments d
LEFT JOIN department_stats ds ON d.id = ds.department_id
LEFT JOIN project_stats ps ON d.id = ps.department_id;

-- 3. ADVANCED JOINS AND SET OPERATIONS
-- =====================================================

-- CROSS JOIN (Cartesian product)
SELECT 
    e.first_name,
    e.last_name,
    d.name as department
FROM employees e
CROSS JOIN departments d
WHERE e.department_id = d.id;  -- This makes it equivalent to INNER JOIN

-- SELF JOIN for comparing employees within same department
SELECT 
    e1.first_name as emp1_first,
    e1.last_name as emp1_last,
    e1.salary as emp1_salary,
    e2.first_name as emp2_first,
    e2.last_name as emp2_last,
    e2.salary as emp2_salary,
    e1.salary - e2.salary as salary_difference
FROM employees e1
JOIN employees e2 ON e1.department_id = e2.department_id
WHERE e1.id < e2.id  -- Avoid duplicate pairs
ORDER BY salary_difference DESC;

-- FULL OUTER JOIN simulation (MySQL doesn't have FULL OUTER JOIN)
SELECT 
    e.first_name,
    e.last_name,
    d.name as department
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id

UNION

SELECT 
    NULL as first_name,
    NULL as last_name,
    d.name as department
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
WHERE e.id IS NULL;

-- 4. ADVANCED SUBQUERIES
-- =====================================================

-- Correlated subquery - find employees with salary above department average
SELECT 
    e.first_name,
    e.last_name,
    e.salary,
    d.name as department
FROM employees e
JOIN departments d ON e.department_id = d.id
WHERE e.salary > (
    SELECT AVG(salary) 
    FROM employees e2 
    WHERE e2.department_id = e.department_id
);

-- EXISTS subquery - find departments with projects
SELECT 
    d.name as department
FROM departments d
WHERE EXISTS (
    SELECT 1 
    FROM projects p 
    WHERE p.department_id = d.id
);

-- IN with subquery - find employees working on high-budget projects
SELECT DISTINCT
    e.first_name,
    e.last_name
FROM employees e
WHERE e.id IN (
    SELECT ep.employee_id
    FROM employee_projects ep
    JOIN projects p ON ep.project_id = p.id
    WHERE p.budget > 200000
);

-- 5. ADVANCED AGGREGATION
-- =====================================================

-- Conditional aggregation with CASE
SELECT 
    d.name as department,
    COUNT(*) as total_employees,
    COUNT(CASE WHEN e.salary > 70000 THEN 1 END) as high_salary_count,
    COUNT(CASE WHEN e.salary BETWEEN 50000 AND 70000 THEN 1 END) as medium_salary_count,
    COUNT(CASE WHEN e.salary < 50000 THEN 1 END) as low_salary_count
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name;

-- Pivot-like query using conditional aggregation
SELECT 
    department_id,
    SUM(CASE WHEN YEAR(hire_date) = 2020 THEN 1 ELSE 0 END) as hires_2020,
    SUM(CASE WHEN YEAR(hire_date) = 2021 THEN 1 ELSE 0 END) as hires_2021,
    SUM(CASE WHEN YEAR(hire_date) = 2022 THEN 1 ELSE 0 END) as hires_2022
FROM employees
GROUP BY department_id;

-- 6. STORED PROCEDURES
-- =====================================================

DELIMITER //

-- Procedure to add a new employee
CREATE PROCEDURE AddEmployee(
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_hire_date DATE,
    IN p_salary DECIMAL(10,2),
    IN p_department_id INT,
    IN p_manager_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id, manager_id)
    VALUES (p_first_name, p_last_name, p_email, p_hire_date, p_salary, p_department_id, p_manager_id);
    
    COMMIT;
    
    SELECT 'Employee added successfully' as message;
END //

-- Procedure to get department statistics
CREATE PROCEDURE GetDepartmentStats(IN p_department_id INT)
BEGIN
    SELECT 
        d.name as department,
        COUNT(e.id) as employee_count,
        AVG(e.salary) as avg_salary,
        MIN(e.salary) as min_salary,
        MAX(e.salary) as max_salary,
        SUM(e.salary) as total_salary
    FROM departments d
    LEFT JOIN employees e ON d.id = e.department_id
    WHERE d.id = p_department_id
    GROUP BY d.id, d.name;
END //

-- Procedure to update employee salary with validation
CREATE PROCEDURE UpdateEmployeeSalary(
    IN p_employee_id INT,
    IN p_new_salary DECIMAL(10,2)
)
BEGIN
    DECLARE current_salary DECIMAL(10,2);
    DECLARE salary_change_percent DECIMAL(5,2);
    
    -- Get current salary
    SELECT salary INTO current_salary
    FROM employees
    WHERE id = p_employee_id;
    
    IF current_salary IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Employee not found';
    END IF;
    
    -- Calculate salary change percentage
    SET salary_change_percent = ((p_new_salary - current_salary) / current_salary) * 100;
    
    -- Validate salary change (max 20% increase, max 10% decrease)
    IF salary_change_percent > 20 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary increase cannot exceed 20%';
    ELSEIF salary_change_percent < -10 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary decrease cannot exceed 10%';
    END IF;
    
    -- Update salary
    UPDATE employees
    SET salary = p_new_salary
    WHERE id = p_employee_id;
    
    SELECT 
        'Salary updated successfully' as message,
        current_salary as old_salary,
        p_new_salary as new_salary,
        salary_change_percent as change_percent;
END //

DELIMITER ;

-- 7. TRIGGERS
-- =====================================================

-- Trigger to log salary changes
CREATE TABLE salary_change_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT NOT NULL,
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    change_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    change_type ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL
);

DELIMITER //

CREATE TRIGGER after_employee_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary != NEW.salary THEN
        INSERT INTO salary_change_log (employee_id, old_salary, new_salary, change_type)
        VALUES (NEW.id, OLD.salary, NEW.salary, 'UPDATE');
    END IF;
END //

CREATE TRIGGER after_employee_insert
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO salary_change_log (employee_id, old_salary, new_salary, change_type)
    VALUES (NEW.id, NULL, NEW.salary, 'INSERT');
END //

DELIMITER ;

-- 8. VIEWS
-- =====================================================

-- Create a view for employee details
CREATE VIEW employee_details AS
SELECT 
    e.id,
    e.first_name,
    e.last_name,
    e.email,
    e.hire_date,
    e.salary,
    d.name as department,
    d.location as department_location,
    CONCAT(m.first_name, ' ', m.last_name) as manager_name,
    DATEDIFF(CURRENT_DATE, e.hire_date) as days_employed
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id
LEFT JOIN employees m ON e.manager_id = m.id;

-- Create a view for project summary
CREATE VIEW project_summary AS
SELECT 
    p.id,
    p.name as project_name,
    p.description,
    p.start_date,
    p.end_date,
    p.budget,
    p.status,
    d.name as department,
    COUNT(ep.employee_id) as team_size,
    SUM(ep.hours_worked) as total_hours_worked
FROM projects p
LEFT JOIN departments d ON p.department_id = d.id
LEFT JOIN employee_projects ep ON p.id = ep.project_id
GROUP BY p.id, p.name, p.description, p.start_date, p.end_date, p.budget, p.status, d.name;

-- 9. ADVANCED DATA ANALYSIS QUERIES
-- =====================================================

-- Employee retention analysis
SELECT 
    YEAR(hire_date) as hire_year,
    COUNT(*) as employees_hired,
    COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, hire_date) > 365 THEN 1 END) as employees_retained_1_year,
    COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, hire_date) > 730 THEN 1 END) as employees_retained_2_years,
    ROUND(COUNT(CASE WHEN DATEDIFF(CURRENT_DATE, hire_date) > 365 THEN 1 END) * 100.0 / COUNT(*), 2) as retention_rate_1_year
FROM employees
GROUP BY YEAR(hire_date)
ORDER BY hire_year;

-- Salary distribution analysis
SELECT 
    CASE 
        WHEN salary < 50000 THEN 'Under 50K'
        WHEN salary BETWEEN 50000 AND 60000 THEN '50K-60K'
        WHEN salary BETWEEN 60000 AND 70000 THEN '60K-70K'
        WHEN salary BETWEEN 70000 AND 80000 THEN '70K-80K'
        WHEN salary BETWEEN 80000 AND 90000 THEN '80K-90K'
        ELSE 'Over 90K'
    END as salary_range,
    COUNT(*) as employee_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM employees), 2) as percentage
FROM employees
GROUP BY 
    CASE 
        WHEN salary < 50000 THEN 'Under 50K'
        WHEN salary BETWEEN 50000 AND 60000 THEN '50K-60K'
        WHEN salary BETWEEN 60000 AND 70000 THEN '60K-70K'
        WHEN salary BETWEEN 70000 AND 80000 THEN '70K-80K'
        WHEN salary BETWEEN 80000 AND 90000 THEN '80K-90K'
        ELSE 'Over 90K'
    END
ORDER BY MIN(salary);

-- Project efficiency analysis
SELECT 
    p.name as project,
    p.budget,
    COUNT(ep.employee_id) as team_size,
    SUM(ep.hours_worked) as total_hours,
    p.budget / SUM(ep.hours_worked) as budget_per_hour,
    CASE 
        WHEN p.status = 'COMPLETED' THEN 'Completed'
        WHEN p.status = 'IN_PROGRESS' THEN 'In Progress'
        ELSE 'Planning/On Hold'
    END as project_status
FROM projects p
LEFT JOIN employee_projects ep ON p.id = ep.project_id
GROUP BY p.id, p.name, p.budget, p.status
HAVING total_hours > 0
ORDER BY budget_per_hour DESC;

-- 10. PERFORMANCE OPTIMIZATION TECHNIQUES
-- =====================================================

-- Create composite indexes for common query patterns
CREATE INDEX idx_employees_dept_salary ON employees(department_id, salary);
CREATE INDEX idx_employees_hire_date_dept ON employees(hire_date, department_id);
CREATE INDEX idx_projects_dept_status ON projects(department_id, status);
CREATE INDEX idx_employee_projects_employee ON employee_projects(employee_id, project_id);

-- Analyze query performance
EXPLAIN FORMAT=JSON
SELECT 
    e.first_name,
    e.last_name,
    d.name as department,
    COUNT(ep.project_id) as project_count
FROM employees e
JOIN departments d ON e.department_id = d.id
LEFT JOIN employee_projects ep ON e.id = ep.employee_id
WHERE e.salary > 70000
GROUP BY e.id, e.first_name, e.last_name, d.name
HAVING project_count > 0;

-- 11. ADVANCED EXERCISES
-- =====================================================

-- Exercise 1: Find the top 3 departments by employee efficiency (salary vs projects)
WITH dept_efficiency AS (
    SELECT 
        d.id,
        d.name,
        COUNT(DISTINCT e.id) as employee_count,
        COUNT(DISTINCT p.id) as project_count,
        AVG(e.salary) as avg_salary,
        SUM(p.budget) as total_project_budget
    FROM departments d
    LEFT JOIN employees e ON d.id = e.department_id
    LEFT JOIN projects p ON d.id = p.department_id
    GROUP BY d.id, d.name
    HAVING employee_count > 0
)
SELECT 
    name,
    employee_count,
    project_count,
    avg_salary,
    total_project_budget,
    ROUND(total_project_budget / employee_count, 2) as efficiency_score
FROM dept_efficiency
ORDER BY efficiency_score DESC
LIMIT 3;

-- Exercise 2: Calculate employee contribution to project success
SELECT 
    e.first_name,
    e.last_name,
    p.name as project,
    ep.hours_worked,
    e.salary,
    ROUND((e.salary / 2080) * ep.hours_worked, 2) as labor_cost,
    ROUND((ep.hours_worked / p.budget) * 100, 2) as cost_efficiency_percent
FROM employees e
JOIN employee_projects ep ON e.id = ep.employee_id
JOIN projects p ON ep.project_id = p.id
WHERE p.status = 'COMPLETED'
ORDER BY cost_efficiency_percent DESC;

-- Exercise 3: Find salary anomalies (employees with significantly different salaries from department average)
WITH dept_avg_salary AS (
    SELECT 
        department_id,
        AVG(salary) as avg_salary,
        STDDEV(salary) as salary_stddev
    FROM employees
    GROUP BY department_id
)
SELECT 
    e.first_name,
    e.last_name,
    e.salary,
    d.name as department,
    das.avg_salary as dept_avg_salary,
    ROUND((e.salary - das.avg_salary) / das.salary_stddev, 2) as z_score
FROM employees e
JOIN departments d ON e.department_id = d.id
JOIN dept_avg_salary das ON e.department_id = das.department_id
WHERE ABS((e.salary - das.avg_salary) / das.salary_stddev) > 2
ORDER BY ABS(z_score) DESC;

-- 12. CLEANUP AND MAINTENANCE
-- =====================================================

-- Show all created objects
SHOW TABLES;
SHOW PROCEDURES;
SHOW TRIGGERS;
SHOW INDEXES FROM employees;

-- Analyze table statistics
ANALYZE TABLE employees;
ANALYZE TABLE departments;
ANALYZE TABLE projects;
ANALYZE TABLE employee_projects;

-- Check table sizes
SELECT 
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS 'Size (MB)'
FROM information_schema.tables
WHERE table_schema = 'company_db'
ORDER BY (data_length + index_length) DESC;

-- =====================================================
-- END OF ADVANCED SQL
-- =====================================================
-- 
-- Key Advanced Concepts Covered:
-- 1. Window Functions for analytical queries
-- 2. CTEs for complex query organization
-- 3. Stored Procedures for business logic
-- 4. Triggers for data integrity
-- 5. Views for data abstraction
-- 6. Advanced aggregation techniques
-- 7. Performance optimization
-- 8. Complex data analysis patterns
-- 
-- Next Steps:
-- 1. Practice with real datasets
-- 2. Learn database design principles
-- 3. Study query optimization techniques
-- 4. Explore NoSQL alternatives
-- 5. Learn database administration
