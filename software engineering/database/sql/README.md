# 📊 SQL & Relational Databases

## 🎯 Learning Objectives

Master SQL fundamentals and relational database concepts:
- **Basic Queries**: SELECT, INSERT, UPDATE, DELETE
- **Data Manipulation**: Joins, subqueries, and aggregations
- **Advanced SQL**: Stored procedures, triggers, and views
- **Performance**: Indexing and query optimization

## 📚 SQL Fundamentals

### **1. Basic SELECT Statements**

#### **Simple SELECT**
```sql
-- Basic selection
SELECT * FROM users;

-- Select specific columns
SELECT id, name, email FROM users;

-- Filter with WHERE
SELECT name, email FROM users WHERE age > 18;

-- Sort results
SELECT name, age FROM users ORDER BY age DESC;
```

#### **Filtering and Conditions**
```sql
-- Multiple conditions with AND/OR
SELECT * FROM products 
WHERE price > 100 AND category = 'Electronics';

-- Pattern matching with LIKE
SELECT * FROM users WHERE name LIKE 'John%';

-- NULL handling
SELECT * FROM users WHERE email IS NOT NULL;

-- Range queries
SELECT * FROM orders WHERE order_date BETWEEN '2023-01-01' AND '2023-12-31';
```

### **2. Data Manipulation Language (DML)**

#### **INSERT Operations**
```sql
-- Insert single row
INSERT INTO users (name, email, age) VALUES ('John Doe', 'john@example.com', 25);

-- Insert multiple rows
INSERT INTO users (name, email, age) VALUES 
  ('Jane Smith', 'jane@example.com', 30),
  ('Bob Johnson', 'bob@example.com', 35);

-- Insert from another table
INSERT INTO user_backup 
SELECT * FROM users WHERE created_at < '2023-01-01';
```

#### **UPDATE Operations**
```sql
-- Update single row
UPDATE users SET age = 26 WHERE id = 1;

-- Update multiple columns
UPDATE users SET 
  name = 'John Smith',
  email = 'john.smith@example.com'
WHERE id = 1;

-- Update with conditions
UPDATE products SET price = price * 1.1 WHERE category = 'Electronics';
```

#### **DELETE Operations**
```sql
-- Delete specific rows
DELETE FROM users WHERE id = 1;

-- Delete with conditions
DELETE FROM orders WHERE order_date < '2022-01-01';

-- Delete all rows (be careful!)
DELETE FROM temp_table;
```

### **3. Joins and Relationships**

#### **INNER JOIN**
```sql
-- Basic inner join
SELECT u.name, o.order_date, o.total
FROM users u
INNER JOIN orders o ON u.id = o.user_id;

-- Multiple table joins
SELECT u.name, p.name as product_name, oi.quantity
FROM users u
INNER JOIN orders o ON u.id = o.user_id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id;
```

#### **LEFT JOIN (LEFT OUTER JOIN)**
```sql
-- Get all users and their orders (if any)
SELECT u.name, o.order_date
FROM users u
LEFT JOIN orders o ON u.id = o.user_id;

-- Find users without orders
SELECT u.name
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
WHERE o.id IS NULL;
```

#### **RIGHT JOIN and FULL JOIN**
```sql
-- Right join example
SELECT p.name, oi.quantity
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.id;

-- Full outer join (PostgreSQL syntax)
SELECT u.name, o.order_date
FROM users u
FULL OUTER JOIN orders o ON u.id = o.user_id;
```

### **4. Aggregation and Grouping**

#### **Aggregate Functions**
```sql
-- Basic aggregates
SELECT 
  COUNT(*) as total_users,
  AVG(age) as average_age,
  MIN(age) as youngest_user,
  MAX(age) as oldest_user,
  SUM(age) as total_age
FROM users;

-- Group by category
SELECT 
  category,
  COUNT(*) as product_count,
  AVG(price) as average_price
FROM products
GROUP BY category;
```

#### **HAVING Clause**
```sql
-- Filter grouped results
SELECT 
  category,
  COUNT(*) as product_count,
  AVG(price) as average_price
FROM products
GROUP BY category
HAVING COUNT(*) > 5 AND AVG(price) > 100;
```

### **5. Subqueries and CTEs**

#### **Subqueries in WHERE**
```sql
-- Find users who placed orders
SELECT name FROM users 
WHERE id IN (SELECT DISTINCT user_id FROM orders);

-- Find products above average price
SELECT name, price FROM products 
WHERE price > (SELECT AVG(price) FROM products);
```

#### **Common Table Expressions (CTEs)**
```sql
-- Using CTEs for complex queries
WITH user_orders AS (
  SELECT user_id, COUNT(*) as order_count
  FROM orders
  GROUP BY user_id
),
active_users AS (
  SELECT user_id FROM user_orders WHERE order_count > 5
)
SELECT u.name, uo.order_count
FROM users u
INNER JOIN user_orders uo ON u.id = uo.user_id
INNER JOIN active_users au ON u.id = au.user_id;
```

## 🏗️ Database Schema Examples

### **E-commerce Database**
```sql
-- Users table
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Products table
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL,
  category_id INTEGER REFERENCES categories(id),
  stock_quantity INTEGER DEFAULT 0
);

-- Orders table
CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES users(id),
  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  total_amount DECIMAL(10,2) NOT NULL,
  status VARCHAR(50) DEFAULT 'pending'
);
```

### **Social Media Database**
```sql
-- Users table
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  bio TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Posts table
CREATE TABLE posts (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES users(id),
  content TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Followers table (many-to-many relationship)
CREATE TABLE followers (
  follower_id INTEGER REFERENCES users(id),
  following_id INTEGER REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (follower_id, following_id)
);
```

## 🚀 Advanced SQL Concepts

### **1. Stored Procedures**
```sql
-- Create a stored procedure
CREATE OR REPLACE FUNCTION get_user_orders(user_id_param INTEGER)
RETURNS TABLE (
  order_id INTEGER,
  order_date TIMESTAMP,
  total_amount DECIMAL(10,2)
) AS $$
BEGIN
  RETURN QUERY
  SELECT o.id, o.order_date, o.total_amount
  FROM orders o
  WHERE o.user_id = user_id_param
  ORDER BY o.order_date DESC;
END;
$$ LANGUAGE plpgsql;

-- Call the stored procedure
SELECT * FROM get_user_orders(1);
```

### **2. Triggers**
```sql
-- Create a trigger function
CREATE OR REPLACE FUNCTION update_stock_trigger()
RETURNS TRIGGER AS $$
BEGIN
  -- Update product stock when order is placed
  UPDATE products 
  SET stock_quantity = stock_quantity - NEW.quantity
  WHERE id = NEW.product_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create the trigger
CREATE TRIGGER update_stock
  AFTER INSERT ON order_items
  FOR EACH ROW
  EXECUTE FUNCTION update_stock_trigger();
```

### **3. Views**
```sql
-- Create a view for user order summary
CREATE VIEW user_order_summary AS
SELECT 
  u.id,
  u.name,
  COUNT(o.id) as total_orders,
  SUM(o.total_amount) as total_spent,
  AVG(o.total_amount) as average_order_value
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name;

-- Query the view
SELECT * FROM user_order_summary WHERE total_orders > 0;
```

## 📊 Performance and Optimization

### **1. Indexing Strategies**
```sql
-- Create indexes for common queries
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_orders_user_date ON orders(user_id, order_date);
CREATE INDEX idx_products_category ON products(category_id);

-- Composite indexes
CREATE INDEX idx_orders_user_status_date ON orders(user_id, status, order_date);
```

### **2. Query Optimization Tips**
```sql
-- Use EXPLAIN to analyze query performance
EXPLAIN ANALYZE 
SELECT u.name, COUNT(o.id) as order_count
FROM users u
INNER JOIN orders o ON u.id = o.user_id
WHERE u.created_at > '2023-01-01'
GROUP BY u.id, u.name
HAVING COUNT(o.id) > 5;

-- Avoid SELECT * in production
-- Use specific columns instead
SELECT id, name, email FROM users WHERE active = true;

-- Use LIMIT for large result sets
SELECT * FROM products ORDER BY created_at DESC LIMIT 100;
```

## 🎯 Practice Exercises

### **Beginner Level**
1. **User Management**
   - Find all users older than 25
   - Count users by age group
   - Find users with Gmail addresses

2. **Product Catalog**
   - List products by category
   - Find products under $50
   - Calculate average price by category

### **Intermediate Level**
1. **Order Analysis**
   - Find top 10 customers by order value
   - Calculate monthly sales trends
   - Identify products never ordered

2. **User Behavior**
   - Find users who haven't ordered in 6 months
   - Calculate customer lifetime value
   - Identify most active user segments

### **Advanced Level**
1. **Complex Analytics**
   - Cohort analysis of user retention
   - Product recommendation system
   - Fraud detection queries

## 📚 Learning Resources

### **Books**
- "SQL for Mere Mortals" by John Viescas
- "SQL Performance Explained" by Markus Winand
- "Learning SQL" by Alan Beaulieu

### **Online Practice**
- **LeetCode**: SQL problems and challenges
- **HackerRank**: SQL tutorials and practice
- **SQLZoo**: Interactive SQL tutorials
- **Mode Analytics**: SQL tutorials and examples

### **Database Setup**
- **PostgreSQL**: Advanced open-source database
- **MySQL**: Popular web application database
- **SQLite**: Lightweight database for learning

## 🚀 Getting Started

### **Week 1: Basic Queries**
- Learn SELECT, WHERE, ORDER BY
- Practice with sample data
- Build simple filtering queries

### **Week 2: Joins and Relationships**
- Master INNER JOIN, LEFT JOIN
- Understand table relationships
- Practice complex join queries

### **Week 3: Aggregation and Grouping**
- Learn COUNT, AVG, SUM, GROUP BY
- Practice data analysis queries
- Build summary reports

### **Week 4: Advanced Concepts**
- Explore subqueries and CTEs
- Learn stored procedures
- Practice performance optimization

---

## 🎉 Ready to Master SQL?

Start with the fundamentals and build your way up to advanced database operations. Remember:

- **Practice Daily**: Write queries every day
- **Build Projects**: Apply SQL to real applications
- **Optimize Queries**: Learn to write efficient SQL
- **Understand Data**: Think about relationships and structure

**Happy SQL learning! 📊✨**

---

*Last updated: [Current Date] | [Your Name]*
