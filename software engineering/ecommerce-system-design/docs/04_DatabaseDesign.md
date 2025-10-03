# 🗄️ **Database Design: E-Commerce System**

## 🎯 **Database Architecture Overview**

This document provides comprehensive database design for our e-commerce platform, including schemas, relationships, indexing strategies, and optimization techniques.

## 🏗️ **Database Technology Stack**

### **Primary Databases:**
- **MySQL 8.0:** Relational data (users, orders, products, inventory)
- **MongoDB 5.0:** Document data (reviews, analytics, user preferences)
- **Redis 6.0:** Caching and session management
- **Elasticsearch 8.0:** Search and analytics

### **Database Selection Rationale:**
- **MySQL:** ACID compliance for transactional data
- **MongoDB:** Flexible schema for dynamic content
- **Redis:** High-performance caching and sessions
- **Elasticsearch:** Advanced search and analytics capabilities

## 📊 **Complete Database Schema**

### **1. Core User Management Tables**

```sql
-- Users table (sharded by user_id)
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    date_of_birth DATE,
    gender ENUM('male', 'female', 'other', 'prefer_not_to_say'),
    is_verified BOOLEAN DEFAULT FALSE,
    email_verified_at TIMESTAMP NULL,
    phone_verified_at TIMESTAMP NULL,
    status ENUM('active', 'inactive', 'suspended', 'deleted') DEFAULT 'active',
    last_login_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at),
    INDEX idx_last_login (last_login_at)
);

-- User profiles (extended information)
CREATE TABLE user_profiles (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL UNIQUE,
    avatar_url VARCHAR(500),
    bio TEXT,
    website VARCHAR(255),
    social_links JSON,
    preferences JSON,
    notification_settings JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- User addresses
CREATE TABLE user_addresses (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    address_type ENUM('home', 'work', 'billing', 'shipping', 'other'),
    recipient_name VARCHAR(200),
    company VARCHAR(200),
    street_address VARCHAR(255),
    street_address_2 VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    phone VARCHAR(20),
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_address_type (address_type),
    INDEX idx_country (country),
    INDEX idx_city (city)
);

-- User roles and permissions
CREATE TABLE roles (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_roles (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_role (user_id, role_id)
);

CREATE TABLE permissions (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    resource VARCHAR(100),
    action VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE role_permissions (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    role_id BIGINT NOT NULL,
    permission_id BIGINT NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE,
    UNIQUE KEY unique_role_permission (role_id, permission_id)
);
```

### **2. Product Catalog Tables**

```sql
-- Categories table
CREATE TABLE categories (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    parent_id BIGINT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    image_url VARCHAR(500),
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INT DEFAULT 0,
    meta_title VARCHAR(255),
    meta_description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_parent_id (parent_id),
    INDEX idx_slug (slug),
    INDEX idx_is_active (is_active),
    INDEX idx_sort_order (sort_order)
);

-- Products table (sharded by category_id)
CREATE TABLE products (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    short_description VARCHAR(500),
    sku VARCHAR(100) UNIQUE NOT NULL,
    category_id BIGINT NOT NULL,
    brand_id BIGINT,
    manufacturer VARCHAR(200),
    model_number VARCHAR(100),
    base_price DECIMAL(10,2) NOT NULL,
    sale_price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    weight DECIMAL(8,3),
    dimensions JSON,
    color VARCHAR(100),
    material VARCHAR(200),
    warranty_info TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_bestseller BOOLEAN DEFAULT FALSE,
    stock_status ENUM('in_stock', 'out_of_stock', 'low_stock', 'pre_order') DEFAULT 'in_stock',
    meta_title VARCHAR(255),
    meta_description TEXT,
    tags JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (brand_id) REFERENCES brands(id),
    INDEX idx_category_id (category_id),
    INDEX idx_brand_id (brand_id),
    INDEX idx_sku (sku),
    INDEX idx_is_active (is_active),
    INDEX idx_stock_status (stock_status),
    INDEX idx_price_range (base_price),
    INDEX idx_created_at (created_at)
);

-- Product variants
CREATE TABLE product_variants (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    variant_type VARCHAR(50) NOT NULL, -- size, color, style, etc.
    variant_value VARCHAR(100) NOT NULL,
    price_adjustment DECIMAL(10,2) DEFAULT 0,
    sku VARCHAR(100) UNIQUE NOT NULL,
    stock_quantity INT DEFAULT 0,
    min_stock_level INT DEFAULT 0,
    weight_adjustment DECIMAL(8,3) DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_product_id (product_id),
    INDEX idx_variant_type (variant_type),
    INDEX idx_sku (sku),
    INDEX idx_stock_quantity (stock_quantity)
);

-- Product images
CREATE TABLE product_images (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255),
    image_type ENUM('main', 'gallery', 'thumbnail') DEFAULT 'gallery',
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_product_id (product_id),
    INDEX idx_image_type (image_type),
    INDEX idx_sort_order (sort_order)
);

-- Brands table
CREATE TABLE brands (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    logo_url VARCHAR(500),
    website VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_name (name),
    INDEX idx_is_active (is_active)
);
```

### **3. Order Management Tables**

```sql
-- Orders table (sharded by date)
CREATE TABLE orders (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    user_id BIGINT NOT NULL,
    status ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled', 'returned') DEFAULT 'pending',
    total_amount DECIMAL(10,2) NOT NULL,
    subtotal_amount DECIMAL(10,2) NOT NULL,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    shipping_amount DECIMAL(10,2) DEFAULT 0,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    coupon_code VARCHAR(100),
    shipping_address_id BIGINT,
    billing_address_id BIGINT,
    payment_status ENUM('pending', 'paid', 'failed', 'refunded', 'partially_refunded') DEFAULT 'pending',
    payment_method VARCHAR(100),
    shipping_method VARCHAR(100),
    estimated_delivery_date DATE,
    actual_delivery_date DATE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (shipping_address_id) REFERENCES user_addresses(id),
    FOREIGN KEY (billing_address_id) REFERENCES user_addresses(id),
    INDEX idx_order_number (order_number),
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_payment_status (payment_status),
    INDEX idx_created_at (created_at),
    INDEX idx_estimated_delivery (estimated_delivery_date)
);

-- Order items
CREATE TABLE order_items (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    variant_id BIGINT,
    product_name VARCHAR(255) NOT NULL,
    product_sku VARCHAR(100) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (variant_id) REFERENCES product_variants(id),
    INDEX idx_order_id (order_id),
    INDEX idx_product_id (product_id)
);

-- Order status history
CREATE TABLE order_status_history (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    status VARCHAR(100) NOT NULL,
    status_details TEXT,
    changed_by BIGINT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (changed_by) REFERENCES users(id),
    INDEX idx_order_id (order_id),
    INDEX idx_changed_at (changed_at)
);

-- Shopping cart (Redis-based, but schema for persistence)
CREATE TABLE shopping_carts (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT,
    session_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_user_id (user_id),
    INDEX idx_session_id (session_id)
);

CREATE TABLE cart_items (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    cart_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    variant_id BIGINT,
    quantity INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (cart_id) REFERENCES shopping_carts(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (variant_id) REFERENCES product_variants(id),
    INDEX idx_cart_id (cart_id),
    INDEX idx_product_id (product_id)
);
```

### **4. Inventory Management Tables**

```sql
-- Inventory table
CREATE TABLE inventory (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    variant_id BIGINT,
    warehouse_id BIGINT NOT NULL,
    current_stock INT DEFAULT 0,
    reserved_stock INT DEFAULT 0,
    available_stock INT DEFAULT 0,
    min_stock_level INT DEFAULT 0,
    max_stock_level INT,
    reorder_point INT DEFAULT 0,
    reorder_quantity INT DEFAULT 0,
    last_restocked_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (variant_id) REFERENCES product_variants(id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id),
    UNIQUE KEY unique_inventory_item (product_id, variant_id, warehouse_id),
    INDEX idx_product_variant (product_id, variant_id),
    INDEX idx_warehouse_id (warehouse_id),
    INDEX idx_stock_levels (current_stock, available_stock)
);

-- Warehouses
CREATE TABLE warehouses (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    phone VARCHAR(20),
    email VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Stock movements
CREATE TABLE stock_movements (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    inventory_id BIGINT NOT NULL,
    movement_type ENUM('in', 'out', 'adjustment', 'transfer', 'return') NOT NULL,
    quantity INT NOT NULL,
    reference_type ENUM('order', 'purchase', 'adjustment', 'transfer') NOT NULL,
    reference_id BIGINT NOT NULL,
    notes TEXT,
    created_by BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (inventory_id) REFERENCES inventory(id),
    FOREIGN KEY (created_by) REFERENCES users(id),
    INDEX idx_inventory_id (inventory_id),
    INDEX idx_movement_type (movement_type),
    INDEX idx_reference (reference_type, reference_id),
    INDEX idx_created_at (created_at)
);
```

### **5. Payment and Financial Tables**

```sql
-- Payment methods
CREATE TABLE payment_methods (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    payment_type ENUM('credit_card', 'debit_card', 'bank_account', 'digital_wallet', 'cryptocurrency') NOT NULL,
    provider VARCHAR(100),
    account_number VARCHAR(255), -- encrypted
    expiry_date DATE,
    card_type VARCHAR(50),
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_payment_type (payment_type),
    INDEX idx_is_default (is_default)
);

-- Transactions
CREATE TABLE transactions (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    payment_method_id BIGINT,
    transaction_id VARCHAR(255) UNIQUE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    status ENUM('pending', 'processing', 'completed', 'failed', 'cancelled', 'refunded') DEFAULT 'pending',
    gateway_response JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (payment_method_id) REFERENCES payment_methods(id),
    INDEX idx_order_id (order_id),
    INDEX idx_transaction_id (transaction_id),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
);

-- Refunds
CREATE TABLE refunds (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    transaction_id BIGINT NOT NULL,
    order_id BIGINT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    reason TEXT,
    status ENUM('pending', 'processed', 'failed') DEFAULT 'pending',
    processed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (transaction_id) REFERENCES transactions(id),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    INDEX idx_transaction_id (transaction_id),
    INDEX idx_order_id (order_id),
    INDEX idx_status (status)
);
```

## 🔄 **MongoDB Collections (Document Database)**

### **1. Product Reviews Collection**
```javascript
// Product reviews collection
{
  _id: ObjectId,
  product_id: Number,
  user_id: Number,
  rating: Number, // 1-5 stars
  title: String,
  content: String,
  images: [String], // URLs to review images
  helpful_votes: Number,
  total_votes: Number,
  verified_purchase: Boolean,
  review_date: Date,
  helpful_voters: [Number], // Array of user IDs who found it helpful
  created_at: Date,
  updated_at: Date
}

// Indexes
db.reviews.createIndex({ "product_id": 1, "rating": -1 })
db.reviews.createIndex({ "user_id": 1 })
db.reviews.createIndex({ "review_date": -1 })
db.reviews.createIndex({ "helpful_votes": -1 })
```

### **2. User Preferences Collection**
```javascript
// User preferences collection
{
  _id: ObjectId,
  user_id: Number,
  preferences: {
    language: String,
    currency: String,
    timezone: String,
    email_notifications: {
      order_updates: Boolean,
      promotions: Boolean,
      newsletters: Boolean
    },
    push_notifications: {
      order_updates: Boolean,
      promotions: Boolean,
      recommendations: Boolean
    },
    privacy_settings: {
      profile_visibility: String,
      activity_sharing: Boolean
    }
  },
  search_history: [String],
  recently_viewed: [Number], // Product IDs
  wishlist: [Number], // Product IDs
  created_at: Date,
  updated_at: Date
}

// Indexes
db.user_preferences.createIndex({ "user_id": 1 })
db.user_preferences.createIndex({ "preferences.language": 1 })
db.user_preferences.createIndex({ "preferences.currency": 1 })
```

### **3. Analytics Collection**
```javascript
// User behavior analytics collection
{
  _id: ObjectId,
  user_id: Number,
  session_id: String,
  page_views: [{
    page_url: String,
    page_title: String,
    time_spent: Number, // seconds
    timestamp: Date
  }],
  product_interactions: [{
    product_id: Number,
    action: String, // view, add_to_cart, purchase, review
    timestamp: Date,
    session_id: String
  }],
  search_queries: [{
    query: String,
    results_count: Number,
    clicked_results: [Number], // Product IDs
    timestamp: Date
  }],
  created_at: Date,
  updated_at: Date
}

// Indexes
db.user_analytics.createIndex({ "user_id": 1 })
db.user_analytics.createIndex({ "session_id": 1 })
db.user_analytics.createIndex({ "product_interactions.product_id": 1 })
db.user_analytics.createIndex({ "product_interactions.action": 1 })
db.user_analytics.createIndex({ "search_queries.timestamp": -1 })
```

## 🔍 **Elasticsearch Indexes (Search Engine)**

### **1. Product Search Index**
```json
{
  "mappings": {
    "properties": {
      "id": { "type": "long" },
      "name": { 
        "type": "text",
        "analyzer": "standard",
        "fields": {
          "keyword": { "type": "keyword" },
          "suggest": { "type": "completion" }
        }
      },
      "description": { "type": "text", "analyzer": "standard" },
      "category_id": { "type": "long" },
      "category_name": { "type": "keyword" },
      "brand": { "type": "keyword" },
      "price": { "type": "float" },
      "rating": { "type": "float" },
      "review_count": { "type": "integer" },
      "tags": { "type": "keyword" },
      "attributes": { "type": "object" },
      "created_at": { "type": "date" },
      "is_active": { "type": "boolean" }
    }
  },
  "settings": {
    "analysis": {
      "analyzer": {
        "product_analyzer": {
          "type": "custom",
          "tokenizer": "standard",
          "filter": ["lowercase", "stop", "snowball"]
        }
      }
    }
  }
}
```

## 📊 **Redis Data Structures (Cache)**

### **1. Session Management**
```redis
# User sessions
SET session:{session_id} "{user_id, email, roles, permissions, expires_at}"
EXPIRE session:{session_id} 3600

# User profile cache
SET user:{user_id}:profile "{user_data}"
EXPIRE user:{user_id}:profile 1800

# User permissions cache
SET user:{user_id}:permissions "{permissions_array}"
EXPIRE user:{user_id}:permissions 3600
```

### **2. Shopping Cart**
```redis
# Cart data
HSET cart:{user_id} product:{product_id}:{variant_id} "{quantity, price, added_at}"
EXPIRE cart:{user_id} 604800 # 7 days

# Cart metadata
SET cart:{user_id}:metadata "{total_items, total_amount, last_updated}"
EXPIRE cart:{user_id}:metadata 604800
```

### **3. Product Cache**
```redis
# Product details
SET product:{product_id} "{product_data}"
EXPIRE product:{product_id} 3600

# Product search results
SET search:{query_hash} "{search_results}"
EXPIRE search:{query_hash} 1800

# Product recommendations
SET recommendations:{user_id} "{recommended_products}"
EXPIRE recommendations:{user_id} 7200
```

## 🚀 **Database Optimization Strategies**

### **1. Indexing Strategy**
```sql
-- Composite indexes for common queries
CREATE INDEX idx_products_search ON products(is_active, category_id, base_price, created_at);
CREATE INDEX idx_orders_user_status ON orders(user_id, status, created_at);
CREATE INDEX idx_inventory_stock ON inventory(product_id, variant_id, current_stock);

-- Partial indexes for active records
CREATE INDEX idx_active_products ON products(id) WHERE is_active = TRUE;
CREATE INDEX idx_active_orders ON orders(id) WHERE status NOT IN ('cancelled', 'returned');

-- Covering indexes for frequently accessed data
CREATE INDEX idx_product_catalog ON products(id, name, base_price, image_url, category_id) 
WHERE is_active = TRUE;
```

### **2. Partitioning Strategy**
```sql
-- Partition orders by date
ALTER TABLE orders PARTITION BY RANGE (YEAR(created_at)) (
    PARTITION p2023 VALUES LESS THAN (2024),
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p2025 VALUES LESS THAN (2026),
    PARTITION p_future VALUES LESS THAN MAXVALUE
);

-- Partition inventory by warehouse
ALTER TABLE inventory PARTITION BY HASH(warehouse_id) PARTITIONS 4;
```

### **3. Sharding Strategy**
```sql
-- User sharding by user_id
-- Shard 1: Users 1-1,000,000 (mysql-shard-1)
-- Shard 2: Users 1,000,001-2,000,000 (mysql-shard-2)
-- Shard 3: Users 2,000,001-3,000,000 (mysql-shard-3)

-- Product sharding by category_id
-- Shard 1: Electronics (mysql-product-shard-1)
-- Shard 2: Clothing (mysql-product-shard-2)
-- Shard 3: Books (mysql-product-shard-3)
```

## 🔒 **Data Security & Privacy**

### **1. Encryption Strategy**
```sql
-- Encrypt sensitive data
ALTER TABLE users MODIFY COLUMN phone VARCHAR(255) ENCRYPT;
ALTER TABLE payment_methods MODIFY COLUMN account_number VARCHAR(255) ENCRYPT;

-- Data masking for logs
CREATE VIEW masked_users AS
SELECT 
    id,
    CONCAT(LEFT(email, 3), '***', RIGHT(email, 2)) as masked_email,
    CONCAT(LEFT(first_name, 1), '***') as masked_first_name,
    CONCAT(LEFT(last_name, 1), '***') as masked_last_name
FROM users;
```

### **2. Access Control**
```sql
-- Create read-only user for analytics
CREATE USER 'analytics_user'@'%' IDENTIFIED BY 'strong_password';
GRANT SELECT ON ecommerce.* TO 'analytics_user'@'%';

-- Create application user with limited permissions
CREATE USER 'app_user'@'%' IDENTIFIED BY 'strong_password';
GRANT SELECT, INSERT, UPDATE ON ecommerce.* TO 'app_user'@'%';
GRANT DELETE ON ecommerce.shopping_carts TO 'app_user'@'%';
GRANT DELETE ON ecommerce.cart_items TO 'app_user'@'%';
```

## 📈 **Performance Monitoring**

### **1. Query Performance Tracking**
```sql
-- Enable slow query log
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 1;
SET GLOBAL log_queries_not_using_indexes = 'ON';

-- Create performance monitoring table
CREATE TABLE query_performance (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    query_hash VARCHAR(64),
    query_text TEXT,
    execution_time DECIMAL(10,6),
    rows_examined INT,
    rows_sent INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_query_hash (query_hash),
    INDEX idx_execution_time (execution_time),
    INDEX idx_created_at (created_at)
);
```

### **2. Database Health Checks**
```sql
-- Check table sizes
SELECT 
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS 'Size (MB)',
    table_rows
FROM information_schema.tables 
WHERE table_schema = 'ecommerce'
ORDER BY (data_length + index_length) DESC;

-- Check index usage
SELECT 
    table_name,
    index_name,
    cardinality,
    sub_part,
    packed,
    null,
    index_type
FROM information_schema.statistics 
WHERE table_schema = 'ecommerce'
ORDER BY table_name, index_name;
```

---

## 🎉 **Database Design Summary**

This comprehensive database design provides:

- ✅ **Complete Schema Design:** All necessary tables and relationships
- ✅ **Multi-Database Strategy:** MySQL, MongoDB, Redis, Elasticsearch
- ✅ **Optimization Techniques:** Indexing, partitioning, sharding
- ✅ **Security Measures:** Encryption, access control, data masking
- ✅ **Performance Monitoring:** Query tracking and health checks
- ✅ **Scalability Patterns:** Horizontal scaling and read replicas

**Next Step:** Implement the database schemas and start building the microservices! 🚀
