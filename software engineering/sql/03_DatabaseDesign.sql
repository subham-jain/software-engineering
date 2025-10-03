-- =====================================================
-- DATABASE DESIGN AND NORMALIZATION FOR SOFTWARE ENGINEERS
-- =====================================================

-- This file covers database design principles, normalization, and modeling
-- It's essential for understanding how to structure databases properly

-- 1. DATABASE DESIGN PRINCIPLES
-- =====================================================

-- Good database design follows these principles:
-- 1. Data Integrity - Ensure data accuracy and consistency
-- 2. Performance - Design for efficient querying
-- 3. Scalability - Handle growth in data and users
-- 4. Maintainability - Easy to modify and extend
-- 5. Security - Protect sensitive data

-- 2. NORMALIZATION EXAMPLES
-- =====================================================

-- Example 1: UNNORMALIZED TABLE (Bad Design)
-- This table has multiple values in single fields and repeating groups
CREATE TABLE bad_employee_table (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    phone_numbers VARCHAR(500),  -- Multiple phone numbers in one field
    skills VARCHAR(1000),        -- Multiple skills in one field
    project_assignments TEXT     -- Complex nested data
);

-- Example 2: FIRST NORMAL FORM (1NF)
-- Eliminate repeating groups and ensure atomic values
CREATE TABLE employee_1nf (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    phone_number VARCHAR(20),    -- Single phone number per row
    skill VARCHAR(100),          -- Single skill per row
    project_id INT               -- Single project per row
);

-- Example 3: SECOND NORMAL FORM (2NF)
-- Remove partial dependencies (attributes depend on part of primary key)
CREATE TABLE employee_2nf (
    employee_id INT,
    skill VARCHAR(100),
    skill_level INT,
    PRIMARY KEY (employee_id, skill)  -- Composite primary key
);

-- Example 4: THIRD NORMAL FORM (3NF)
-- Remove transitive dependencies (attributes depend on non-key attributes)
CREATE TABLE employee_3nf (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    department_id INT,           -- Reference to department table
    manager_id INT               -- Reference to employee table
);

CREATE TABLE department_3nf (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100),
    location VARCHAR(100)
);

-- 3. REAL-WORLD DATABASE DESIGN EXAMPLE
-- =====================================================

-- E-commerce System Design
-- This demonstrates proper normalization and relationships

-- Users table (core entity)
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE,
    phone VARCHAR(20),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- User addresses (1-to-many relationship)
CREATE TABLE user_addresses (
    address_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    address_type ENUM('HOME', 'WORK', 'BILLING', 'SHIPPING') NOT NULL,
    street_address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'USA',
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Categories table (hierarchical structure)
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    parent_category_id INT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    slug VARCHAR(100) UNIQUE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id) ON DELETE SET NULL
);

-- Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    category_id INT NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    short_description VARCHAR(500),
    sku VARCHAR(100) UNIQUE NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    sale_price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    weight DECIMAL(8,3),
    dimensions VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    stock_quantity INT DEFAULT 0,
    low_stock_threshold INT DEFAULT 5,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT
);

-- Product images (1-to-many relationship)
CREATE TABLE product_images (
    image_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(200),
    sort_order INT DEFAULT 0,
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- Product variants (for different sizes, colors, etc.)
CREATE TABLE product_variants (
    variant_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    variant_name VARCHAR(100) NOT NULL,
    sku VARCHAR(100) UNIQUE NOT NULL,
    price_adjustment DECIMAL(10,2) DEFAULT 0.00,
    stock_quantity INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- Orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    order_status ENUM('PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED') DEFAULT 'PENDING',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    shipped_date TIMESTAMP NULL,
    delivery_date TIMESTAMP NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    tax_amount DECIMAL(10,2) DEFAULT 0.00,
    shipping_amount DECIMAL(10,2) DEFAULT 0.00,
    discount_amount DECIMAL(10,2) DEFAULT 0.00,
    total_amount DECIMAL(10,2) NOT NULL,
    shipping_address_id INT NOT NULL,
    billing_address_id INT NOT NULL,
    payment_method VARCHAR(100),
    payment_status ENUM('PENDING', 'PAID', 'FAILED', 'REFUNDED') DEFAULT 'PENDING',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    FOREIGN KEY (shipping_address_id) REFERENCES user_addresses(address_id) ON DELETE RESTRICT,
    FOREIGN KEY (billing_address_id) REFERENCES user_addresses(address_id) ON DELETE RESTRICT
);

-- Order items (many-to-many relationship with quantity)
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    variant_id INT NULL,
    product_name VARCHAR(200) NOT NULL,  -- Snapshot of product name at time of order
    sku VARCHAR(100) NOT NULL,           -- Snapshot of SKU at time of order
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE SET NULL
);

-- Shopping cart (temporary data)
CREATE TABLE shopping_cart (
    cart_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,  -- NULL for guest users
    session_id VARCHAR(100) NOT NULL,
    product_id INT NOT NULL,
    variant_id INT NULL,
    quantity INT NOT NULL DEFAULT 1,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE CASCADE
);

-- 4. ADVANCED RELATIONSHIP PATTERNS
-- =====================================================

-- Many-to-Many with additional attributes
CREATE TABLE product_tags (
    product_id INT NOT NULL,
    tag_id INT NOT NULL,
    assigned_by INT NOT NULL,  -- Who assigned this tag
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    confidence_score DECIMAL(3,2) DEFAULT 1.00,  -- AI confidence in tag relevance
    PRIMARY KEY (product_id, tag_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_by) REFERENCES users(user_id) ON DELETE RESTRICT
);

-- Self-referencing relationship (hierarchical data)
CREATE TABLE organizational_units (
    unit_id INT PRIMARY KEY AUTO_INCREMENT,
    parent_unit_id INT NULL,
    unit_name VARCHAR(100) NOT NULL,
    unit_type ENUM('DEPARTMENT', 'TEAM', 'DIVISION', 'BRANCH') NOT NULL,
    manager_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_unit_id) REFERENCES organizational_units(unit_id) ON DELETE CASCADE,
    FOREIGN KEY (manager_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- Polymorphic relationships (using discriminator pattern)
CREATE TABLE notifications (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    notification_type ENUM('ORDER_STATUS', 'PRODUCT_AVAILABILITY', 'PROMOTION', 'SYSTEM') NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    related_entity_type ENUM('ORDER', 'PRODUCT', 'CATEGORY', 'NONE') DEFAULT 'NONE',
    related_entity_id INT NULL,  -- ID of the related entity
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 5. DATA INTEGRITY CONSTRAINTS
-- =====================================================

-- Check constraints for data validation
ALTER TABLE products 
ADD CONSTRAINT chk_price_positive CHECK (price > 0),
ADD CONSTRAINT chk_stock_non_negative CHECK (stock_quantity >= 0),
ADD CONSTRAINT chk_sale_price_valid CHECK (sale_price IS NULL OR sale_price <= price);

ALTER TABLE orders 
ADD CONSTRAINT chk_total_amount_positive CHECK (total_amount > 0),
ADD CONSTRAINT chk_order_dates_valid CHECK (
    (shipped_date IS NULL OR shipped_date >= order_date) AND
    (delivery_date IS NULL OR delivery_date >= shipped_date)
);

-- Unique constraints for business rules
ALTER TABLE products 
ADD CONSTRAINT uk_product_sku UNIQUE (sku);

ALTER TABLE users 
ADD CONSTRAINT uk_user_email UNIQUE (email),
ADD CONSTRAINT uk_user_username UNIQUE (username);

-- 6. INDEXING STRATEGIES
-- =====================================================

-- Primary key indexes (automatically created)
-- user_id, product_id, order_id, etc.

-- Foreign key indexes (for JOIN performance)
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_product_images_product ON product_images(product_id);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);

-- Composite indexes for common query patterns
CREATE INDEX idx_products_category_active ON products(category_id, is_active);
CREATE INDEX idx_orders_user_status ON orders(user_id, order_status);
CREATE INDEX idx_products_price_active ON products(price, is_active);
CREATE INDEX idx_orders_date_status ON orders(order_date, order_status);

-- Covering indexes (include all columns needed for query)
CREATE INDEX idx_products_listing ON products(category_id, is_active, price, name, sku);
CREATE INDEX idx_orders_summary ON orders(user_id, order_status, order_date, total_amount);

-- 7. PARTITIONING STRATEGIES
-- =====================================================

-- Range partitioning by date (for large tables)
-- Note: This is MySQL 8.0+ syntax
CREATE TABLE orders_partitioned (
    order_id INT NOT NULL,
    user_id INT NOT NULL,
    order_date TIMESTAMP NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    -- other columns...
    PRIMARY KEY (order_id, order_date)
) PARTITION BY RANGE (YEAR(order_date)) (
    PARTITION p2022 VALUES LESS THAN (2023),
    PARTITION p2023 VALUES LESS THAN (2024),
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p_future VALUES LESS THAN MAXVALUE
);

-- Hash partitioning for even distribution
CREATE TABLE user_sessions (
    session_id VARCHAR(100) NOT NULL,
    user_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    PRIMARY KEY (session_id)
) PARTITION BY HASH(session_id) PARTITIONS 4;

-- 8. STORED PROCEDURES FOR DATA INTEGRITY
-- =====================================================

DELIMITER //

-- Procedure to add product with validation
CREATE PROCEDURE AddProduct(
    IN p_category_id INT,
    IN p_name VARCHAR(200),
    IN p_description TEXT,
    IN p_sku VARCHAR(100),
    IN p_price DECIMAL(10,2),
    IN p_stock_quantity INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Validate category exists
    IF NOT EXISTS (SELECT 1 FROM categories WHERE category_id = p_category_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid category ID';
    END IF;
    
    -- Validate SKU uniqueness
    IF EXISTS (SELECT 1 FROM products WHERE sku = p_sku) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'SKU already exists';
    END IF;
    
    -- Validate price
    IF p_price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Price must be positive';
    END IF;
    
    -- Insert product
    INSERT INTO products (category_id, name, description, sku, price, stock_quantity)
    VALUES (p_category_id, p_name, p_description, p_sku, p_price, p_stock_quantity);
    
    COMMIT;
    
    SELECT LAST_INSERT_ID() as product_id, 'Product added successfully' as message;
END //

-- Procedure to process order with inventory check
CREATE PROCEDURE ProcessOrder(
    IN p_user_id INT,
    IN p_shipping_address_id INT,
    IN p_billing_address_id INT
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_cart_total DECIMAL(10,2);
    DECLARE v_tax_amount DECIMAL(10,2);
    DECLARE v_shipping_amount DECIMAL(10,2);
    DECLARE v_total_amount DECIMAL(10,2);
    DECLARE v_order_number VARCHAR(50);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Generate order number
    SET v_order_number = CONCAT('ORD-', YEAR(CURRENT_DATE), '-', LPAD(MONTH(CURRENT_DATE), 2, '0'), '-', 
                               LPAD(DAY(CURRENT_DATE), 2, '0'), '-', LPAD(LAST_INSERT_ID(), 6, '0'));
    
    -- Calculate totals
    SELECT 
        SUM(p.price * sc.quantity) as subtotal,
        SUM(p.price * sc.quantity) * 0.08 as tax_amount,  -- 8% tax
        15.00 as shipping_amount  -- Fixed shipping
    INTO v_cart_total, v_tax_amount, v_shipping_amount
    FROM shopping_cart sc
    JOIN products p ON sc.product_id = p.product_id
    WHERE sc.user_id = p_user_id;
    
    SET v_total_amount = v_cart_total + v_tax_amount + v_shipping_amount;
    
    -- Create order
    INSERT INTO orders (user_id, order_number, subtotal, tax_amount, shipping_amount, total_amount,
                       shipping_address_id, billing_address_id)
    VALUES (p_user_id, v_order_number, v_cart_total, v_tax_amount, v_shipping_amount, v_total_amount,
            p_shipping_address_id, p_billing_address_id);
    
    SET v_order_id = LAST_INSERT_ID();
    
    -- Move cart items to order items
    INSERT INTO order_items (order_id, product_id, variant_id, product_name, sku, quantity, unit_price, total_price)
    SELECT 
        v_order_id,
        sc.product_id,
        sc.variant_id,
        p.name,
        COALESCE(pv.sku, p.sku),
        sc.quantity,
        COALESCE(pv.price_adjustment + p.price, p.price),
        sc.quantity * COALESCE(pv.price_adjustment + p.price, p.price)
    FROM shopping_cart sc
    JOIN products p ON sc.product_id = p.product_id
    LEFT JOIN product_variants pv ON sc.variant_id = pv.variant_id
    WHERE sc.user_id = p_user_id;
    
    -- Update inventory
    UPDATE products p
    JOIN shopping_cart sc ON p.product_id = sc.product_id
    SET p.stock_quantity = p.stock_quantity - sc.quantity
    WHERE sc.user_id = p_user_id;
    
    -- Clear shopping cart
    DELETE FROM shopping_cart WHERE user_id = p_user_id;
    
    COMMIT;
    
    SELECT v_order_id as order_id, v_order_number as order_number, 'Order processed successfully' as message;
END //

DELIMITER ;

-- 9. TRIGGERS FOR AUTOMATIC UPDATES
-- =====================================================

DELIMITER //

-- Trigger to update product stock when order is cancelled
CREATE TRIGGER after_order_status_update
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF OLD.order_status != 'CANCELLED' AND NEW.order_status = 'CANCELLED' THEN
        -- Restore inventory
        UPDATE products p
        JOIN order_items oi ON p.product_id = oi.product_id
        SET p.stock_quantity = p.stock_quantity + oi.quantity
        WHERE oi.order_id = NEW.order_id;
    END IF;
END //

-- Trigger to log product price changes
CREATE TRIGGER after_product_price_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF OLD.price != NEW.price THEN
        INSERT INTO price_change_log (product_id, old_price, new_price, change_date)
        VALUES (NEW.product_id, OLD.price, NEW.price, CURRENT_TIMESTAMP);
    END IF;
END //

DELIMITER ;

-- 10. VIEWS FOR DATA ABSTRACTION
-- =====================================================

-- Product catalog view
CREATE VIEW product_catalog AS
SELECT 
    p.product_id,
    p.name,
    p.description,
    p.short_description,
    p.sku,
    p.price,
    p.sale_price,
    COALESCE(p.sale_price, p.price) as display_price,
    p.stock_quantity,
    p.is_active,
    p.is_featured,
    c.name as category_name,
    c.slug as category_slug,
    pi.image_url as primary_image,
    COUNT(DISTINCT oi.order_item_id) as total_orders,
    AVG(oi.unit_price) as avg_order_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN product_images pi ON p.product_id = pi.product_id AND pi.is_primary = TRUE
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE p.is_active = TRUE
GROUP BY p.product_id, p.name, p.description, p.short_description, p.sku, p.price, p.sale_price,
         p.stock_quantity, p.is_active, p.is_featured, c.name, c.slug, pi.image_url;

-- User order summary view
CREATE VIEW user_order_summary AS
SELECT 
    u.user_id,
    u.username,
    u.email,
    u.first_name,
    u.last_name,
    COUNT(o.order_id) as total_orders,
    SUM(o.total_amount) as total_spent,
    AVG(o.total_amount) as avg_order_value,
    MAX(o.order_date) as last_order_date,
    MIN(o.order_date) as first_order_date
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.username, u.email, u.first_name, u.last_name;

-- 11. PERFORMANCE MONITORING QUERIES
-- =====================================================

-- Table size analysis
SELECT 
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS 'Size (MB)',
    ROUND((data_length / 1024 / 1024), 2) AS 'Data (MB)',
    ROUND((index_length / 1024 / 1024), 2) AS 'Index (MB)',
    table_rows
FROM information_schema.tables
WHERE table_schema = 'company_db'
ORDER BY (data_length + index_length) DESC;

-- Index usage statistics
SELECT 
    table_name,
    index_name,
    cardinality,
    sub_part,
    packed,
    null,
    index_type
FROM information_schema.statistics
WHERE table_schema = 'company_db'
ORDER BY table_name, index_name;

-- Slow query analysis (requires slow query log to be enabled)
-- SHOW VARIABLES LIKE 'slow_query_log';
-- SHOW VARIABLES LIKE 'long_query_time';

-- 12. DATABASE MAINTENANCE PROCEDURES
-- =====================================================

-- Regular maintenance tasks
-- 1. Analyze tables for query optimization
ANALYZE TABLE users, products, orders, order_items;

-- 2. Optimize tables (defragment)
OPTIMIZE TABLE users, products, orders, order_items;

-- 3. Check table integrity
CHECK TABLE users, products, orders, order_items;

-- 4. Repair tables if needed
-- REPAIR TABLE table_name;

-- 13. SECURITY BEST PRACTICES
-- =====================================================

-- Create read-only user for reporting
-- CREATE USER 'reporting_user'@'%' IDENTIFIED BY 'strong_password';
-- GRANT SELECT ON company_db.* TO 'reporting_user'@'%';

-- Create application user with limited privileges
-- CREATE USER 'app_user'@'%' IDENTIFIED BY 'strong_password';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON company_db.* TO 'app_user'@'%';

-- Revoke dangerous privileges
-- REVOKE ALL PRIVILEGES ON *.* FROM 'app_user'@'%';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON company_db.* TO 'app_user'@'%';

-- 14. BACKUP AND RECOVERY
-- =====================================================

-- Backup commands (run from command line)
-- mysqldump -u username -p company_db > backup_$(date +%Y%m%d_%H%M%S).sql

-- Restore commands
-- mysql -u username -p company_db < backup_file.sql

-- Point-in-time recovery (requires binary logs)
-- mysqlbinlog --start-datetime="2024-01-01 10:00:00" --stop-datetime="2024-01-01 11:00:00" mysql-bin.000001 | mysql -u root -p

-- =====================================================
-- END OF DATABASE DESIGN
-- =====================================================
-- 
-- Key Design Principles Covered:
-- 1. Normalization (1NF, 2NF, 3NF)
-- 2. Relationship modeling (1:1, 1:N, M:N)
-- 3. Data integrity constraints
-- 4. Indexing strategies
-- 5. Partitioning for performance
-- 6. Security and access control
-- 7. Backup and recovery procedures
-- 
-- Next Steps:
-- 1. Practice designing databases for real scenarios
-- 2. Learn about denormalization for performance
-- 3. Study distributed database systems
-- 4. Explore NoSQL database design patterns
-- 5. Learn database administration tools
