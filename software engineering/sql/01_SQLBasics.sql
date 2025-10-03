-- =====================================================
-- SQL BASICS FOR SOFTWARE ENGINEERS
-- =====================================================

-- 1. CREATING AND MANAGING DATABASES
-- =====================================================

-- Create a new database
CREATE DATABASE IF NOT EXISTS company_db;
USE company_db;

-- Create tables for our examples
CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    department_id INT,
    manager_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE departments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(100),
    budget DECIMAL(12,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE projects (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    budget DECIMAL(12,2),
    status ENUM('PLANNING', 'IN_PROGRESS', 'COMPLETED', 'ON_HOLD') DEFAULT 'PLANNING',
    department_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE employee_projects (
    employee_id INT,
    project_id INT,
    role VARCHAR(100),
    start_date DATE,
    end_date DATE,
    hours_worked DECIMAL(5,2),
    PRIMARY KEY (employee_id, project_id),
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
);

-- 2. INSERTING DATA
-- =====================================================

-- Insert departments
INSERT INTO departments (name, location, budget) VALUES
('Engineering', 'San Francisco', 1000000.00),
('Marketing', 'New York', 500000.00),
('Sales', 'Chicago', 750000.00),
('HR', 'Los Angeles', 300000.00),
('Finance', 'Boston', 400000.00);

-- Insert employees
INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id, manager_id) VALUES
('John', 'Smith', 'john.smith@company.com', '2020-01-15', 75000.00, 1, NULL),
('Sarah', 'Johnson', 'sarah.johnson@company.com', '2020-03-20', 82000.00, 1, 1),
('Michael', 'Brown', 'michael.brown@company.com', '2019-11-10', 68000.00, 2, NULL),
('Emily', 'Davis', 'emily.davis@company.com', '2021-06-01', 55000.00, 2, 3),
('David', 'Wilson', 'david.wilson@company.com', '2020-08-15', 90000.00, 1, 1),
('Lisa', 'Anderson', 'lisa.anderson@company.com', '2021-02-28', 72000.00, 3, NULL),
('Robert', 'Taylor', 'robert.taylor@company.com', '2020-12-01', 65000.00, 3, 6),
('Jennifer', 'Martinez', 'jennifer.martinez@company.com', '2021-09-15', 58000.00, 4, NULL),
('Christopher', 'Garcia', 'christopher.garcia@company.com', '2020-05-20', 78000.00, 1, 1),
('Amanda', 'Rodriguez', 'amanda.rodriguez@company.com', '2021-04-10', 63000.00, 2, 3);

-- Insert projects
INSERT INTO projects (name, description, start_date, end_date, budget, status, department_id) VALUES
('Website Redesign', 'Complete overhaul of company website with modern design', '2023-01-01', '2023-06-30', 150000.00, 'IN_PROGRESS', 1),
('Mobile App Development', 'iOS and Android app for customer portal', '2023-03-01', '2023-12-31', 300000.00, 'PLANNING', 1),
('Marketing Campaign Q1', 'Spring marketing campaign for new product launch', '2023-01-01', '2023-03-31', 75000.00, 'COMPLETED', 2),
('Sales Training Program', 'Comprehensive training for new sales team members', '2023-02-01', '2023-05-31', 25000.00, 'IN_PROGRESS', 3),
('HR System Upgrade', 'Modernize HR management system', '2023-04-01', '2023-09-30', 100000.00, 'PLANNING', 4);

-- Insert employee-project assignments
INSERT INTO employee_projects (employee_id, project_id, role, start_date, end_date, hours_worked) VALUES
(1, 1, 'Project Manager', '2023-01-01', '2023-06-30', 120.5),
(2, 1, 'Frontend Developer', '2023-01-01', '2023-06-30', 180.0),
(5, 1, 'Backend Developer', '2023-01-01', '2023-06-30', 160.0),
(9, 1, 'UI/UX Designer', '2023-01-01', '2023-06-30', 140.0),
(1, 2, 'Project Manager', '2023-03-01', '2023-12-31', 50.0),
(2, 2, 'Mobile Developer', '2023-03-01', '2023-12-31', 200.0),
(3, 3, 'Marketing Manager', '2023-01-01', '2023-03-31', 200.0),
(4, 3, 'Marketing Specialist', '2023-01-01', '2023-03-31', 180.0),
(6, 4, 'Sales Manager', '2023-02-01', '2023-05-31', 100.0),
(7, 4, 'Sales Trainer', '2023-02-01', '2023-05-31', 150.0);

-- 3. BASIC SELECT QUERIES
-- =====================================================

-- Select all employees
SELECT * FROM employees;

-- Select specific columns
SELECT first_name, last_name, email, salary FROM employees;

-- Select with aliases for better readability
SELECT 
    e.first_name AS 'First Name',
    e.last_name AS 'Last Name',
    e.salary AS 'Annual Salary',
    e.hire_date AS 'Hire Date'
FROM employees e;

-- 4. FILTERING DATA WITH WHERE CLAUSE
-- =====================================================

-- Find employees with salary greater than 70000
SELECT first_name, last_name, salary 
FROM employees 
WHERE salary > 70000;

-- Find employees hired in 2021
SELECT first_name, last_name, hire_date 
FROM employees 
WHERE YEAR(hire_date) = 2021;

-- Find employees in Engineering department
SELECT e.first_name, e.last_name, d.name as department
FROM employees e
JOIN departments d ON e.department_id = d.id
WHERE d.name = 'Engineering';

-- Find employees with salary between 60000 and 80000
SELECT first_name, last_name, salary 
FROM employees 
WHERE salary BETWEEN 60000 AND 80000;

-- Find employees whose name starts with 'J'
SELECT first_name, last_name 
FROM employees 
WHERE first_name LIKE 'J%';

-- Find employees with NULL manager (top-level employees)
SELECT first_name, last_name, department_id 
FROM employees 
WHERE manager_id IS NULL;

-- 5. SORTING DATA WITH ORDER BY
-- =====================================================

-- Sort employees by salary (highest first)
SELECT first_name, last_name, salary 
FROM employees 
ORDER BY salary DESC;

-- Sort employees by last name, then first name
SELECT first_name, last_name 
FROM employees 
ORDER BY last_name ASC, first_name ASC;

-- Sort departments by budget (lowest first)
SELECT name, budget 
FROM departments 
ORDER BY budget ASC;

-- 6. LIMITING RESULTS
-- =====================================================

-- Get top 5 highest paid employees
SELECT first_name, last_name, salary 
FROM employees 
ORDER BY salary DESC 
LIMIT 5;

-- Get employees with pagination (page 2, 3 employees per page)
SELECT first_name, last_name, salary 
FROM employees 
ORDER BY salary DESC 
LIMIT 3 OFFSET 3;

-- 7. AGGREGATE FUNCTIONS
-- =====================================================

-- Count total employees
SELECT COUNT(*) as total_employees FROM employees;

-- Calculate average salary
SELECT AVG(salary) as average_salary FROM employees;

-- Find highest and lowest salaries
SELECT 
    MAX(salary) as highest_salary,
    MIN(salary) as lowest_salary
FROM employees;

-- Calculate total budget across all departments
SELECT SUM(budget) as total_budget FROM departments;

-- Count employees per department
SELECT 
    d.name as department,
    COUNT(e.id) as employee_count
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name;

-- 8. GROUPING DATA WITH GROUP BY
-- =====================================================

-- Average salary by department
SELECT 
    d.name as department,
    AVG(e.salary) as avg_salary,
    COUNT(e.id) as employee_count
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name
ORDER BY avg_salary DESC;

-- Project status count
SELECT 
    status,
    COUNT(*) as project_count
FROM projects
GROUP BY status;

-- 9. HAVING CLAUSE (Filtering grouped results)
-- =====================================================

-- Departments with more than 2 employees
SELECT 
    d.name as department,
    COUNT(e.id) as employee_count
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name
HAVING employee_count > 2;

-- Departments with average salary above 70000
SELECT 
    d.name as department,
    AVG(e.salary) as avg_salary
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name
HAVING avg_salary > 70000;

-- 10. JOINS - COMBINING DATA FROM MULTIPLE TABLES
-- =====================================================

-- INNER JOIN - Employees with their departments
SELECT 
    e.first_name,
    e.last_name,
    d.name as department,
    e.salary
FROM employees e
INNER JOIN departments d ON e.department_id = d.id;

-- LEFT JOIN - All departments with employee count (including empty departments)
SELECT 
    d.name as department,
    COUNT(e.id) as employee_count
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name;

-- Multiple JOINs - Employee details with department and manager
SELECT 
    e.first_name,
    e.last_name,
    d.name as department,
    CONCAT(m.first_name, ' ', m.last_name) as manager_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id
LEFT JOIN employees m ON e.manager_id = m.id;

-- 11. SUBQUERIES
-- =====================================================

-- Employees with salary above company average
SELECT first_name, last_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Departments with budget above average
SELECT name, budget
FROM departments
WHERE budget > (SELECT AVG(budget) FROM departments);

-- Employees working on projects with budget > 100000
SELECT DISTINCT e.first_name, e.last_name
FROM employees e
JOIN employee_projects ep ON e.id = ep.employee_id
JOIN projects p ON ep.project_id = p.id
WHERE p.budget > 100000;

-- 12. CASE STATEMENTS (Conditional Logic)
-- =====================================================

-- Salary categories
SELECT 
    first_name,
    last_name,
    salary,
    CASE 
        WHEN salary < 60000 THEN 'Low'
        WHEN salary BETWEEN 60000 AND 80000 THEN 'Medium'
        WHEN salary > 80000 THEN 'High'
        ELSE 'Unknown'
    END as salary_category
FROM employees;

-- Project priority based on budget
SELECT 
    name,
    budget,
    CASE 
        WHEN budget > 200000 THEN 'High Priority'
        WHEN budget BETWEEN 100000 AND 200000 THEN 'Medium Priority'
        ELSE 'Low Priority'
    END as priority
FROM projects;

-- 13. DATE FUNCTIONS
-- =====================================================

-- Employees hired in the last 2 years
SELECT 
    first_name,
    last_name,
    hire_date,
    DATEDIFF(CURRENT_DATE, hire_date) as days_employed
FROM employees
WHERE hire_date >= DATE_SUB(CURRENT_DATE, INTERVAL 2 YEAR);

-- Projects starting this year
SELECT 
    name,
    start_date,
    DATEDIFF(end_date, start_date) as duration_days
FROM projects
WHERE YEAR(start_date) = YEAR(CURRENT_DATE);

-- 14. STRING FUNCTIONS
-- =====================================================

-- Employee full names in different formats
SELECT 
    CONCAT(first_name, ' ', last_name) as full_name,
    UPPER(CONCAT(first_name, ' ', last_name)) as upper_name,
    LOWER(CONCAT(first_name, ' ', last_name)) as lower_name,
    LENGTH(CONCAT(first_name, ' ', last_name)) as name_length
FROM employees;

-- Email domains
SELECT 
    email,
    SUBSTRING_INDEX(email, '@', -1) as email_domain
FROM employees;

-- 15. PRACTICAL EXAMPLES FOR SOFTWARE ENGINEERS
-- =====================================================

-- Find all developers (assuming role contains 'Developer')
SELECT 
    e.first_name,
    e.last_name,
    ep.role,
    p.name as project_name
FROM employees e
JOIN employee_projects ep ON e.id = ep.employee_id
JOIN projects p ON ep.project_id = p.id
WHERE ep.role LIKE '%Developer%';

-- Project resource allocation
SELECT 
    p.name as project,
    COUNT(ep.employee_id) as team_size,
    SUM(ep.hours_worked) as total_hours,
    p.budget / COUNT(ep.employee_id) as budget_per_person
FROM projects p
LEFT JOIN employee_projects ep ON p.id = ep.project_id
GROUP BY p.id, p.name, p.budget;

-- Department efficiency (salary vs budget)
SELECT 
    d.name as department,
    d.budget,
    COUNT(e.id) as employee_count,
    AVG(e.salary) as avg_salary,
    d.budget / COUNT(e.id) as budget_per_employee
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name, d.budget
HAVING employee_count > 0;

-- 16. PERFORMANCE TIPS AND BEST PRACTICES
-- =====================================================

-- Use EXPLAIN to analyze query performance
EXPLAIN SELECT * FROM employees WHERE department_id = 1;

-- Create indexes for better performance
CREATE INDEX idx_employees_department ON employees(department_id);
CREATE INDEX idx_employees_salary ON employees(salary);
CREATE INDEX idx_employees_hire_date ON employees(hire_date);

-- Use LIMIT in development/testing
SELECT * FROM employees LIMIT 100;

-- Avoid SELECT * in production - specify columns
SELECT id, first_name, last_name, email FROM employees;

-- 17. EXERCISES FOR PRACTICE
-- =====================================================

-- Exercise 1: Find the second highest paid employee
SELECT first_name, last_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 1;

-- Exercise 2: Find employees who work on multiple projects
SELECT 
    e.first_name,
    e.last_name,
    COUNT(ep.project_id) as project_count
FROM employees e
JOIN employee_projects ep ON e.id = ep.employee_id
GROUP BY e.id, e.first_name, e.last_name
HAVING project_count > 1;

-- Exercise 3: Calculate total project cost including employee salaries
SELECT 
    p.name as project,
    p.budget as project_budget,
    SUM(e.salary * ep.hours_worked / 2080) as estimated_labor_cost,
    p.budget + SUM(e.salary * ep.hours_worked / 2080) as total_estimated_cost
FROM projects p
JOIN employee_projects ep ON p.id = ep.project_id
JOIN employees e ON ep.employee_id = e.id
GROUP BY p.id, p.name, p.budget;

-- Exercise 4: Find departments with highest salary variance
SELECT 
    d.name as department,
    AVG(e.salary) as avg_salary,
    STDDEV(e.salary) as salary_stddev,
    MAX(e.salary) - MIN(e.salary) as salary_range
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name
HAVING COUNT(e.id) > 1;

-- 18. CLEANUP (Optional - for testing)
-- =====================================================

-- Uncomment these lines if you want to clean up the test data
-- DROP TABLE IF EXISTS employee_projects;
-- DROP TABLE IF EXISTS projects;
-- DROP TABLE IF EXISTS employees;
-- DROP TABLE IF EXISTS departments;
-- DROP DATABASE IF EXISTS company_db;

-- =====================================================
-- END OF SQL BASICS
-- =====================================================
-- 
-- Key Takeaways:
-- 1. Always use appropriate data types and constraints
-- 2. Use JOINs instead of subqueries when possible
-- 3. Create indexes on frequently queried columns
-- 4. Use EXPLAIN to analyze query performance
-- 5. Practice with real-world scenarios
-- 6. Understand the difference between WHERE and HAVING
-- 7. Use appropriate aggregate functions
-- 8. Always test queries with LIMIT in development
