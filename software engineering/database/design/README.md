# 🏗️ Database Design

## 🎯 Learning Objectives

Master database design principles and techniques:
- **Data Modeling**: Conceptual, logical, and physical models
- **Normalization**: 1NF, 2NF, 3NF, and BCNF
- **ER Diagrams**: Entity-relationship modeling and notation
- **Schema Design**: Table structures, relationships, and constraints

## 🗺️ Data Modeling Levels

### **1. Conceptual Model**
- **Purpose**: High-level business concepts and relationships
- **Audience**: Business stakeholders and analysts
- **Focus**: What data exists and how it relates
- **Notation**: Simple boxes and lines

### **2. Logical Model**
- **Purpose**: Detailed data structure without implementation details
- **Audience**: Database designers and developers
- **Focus**: Tables, columns, relationships, and constraints
- **Notation**: ER diagrams with detailed attributes

### **3. Physical Model**
- **Purpose**: Actual database implementation
- **Audience**: Database administrators and developers
- **Focus**: Indexes, storage, performance, and specific DBMS features
- **Notation**: DDL scripts and database-specific optimizations

## 🏗️ Entity-Relationship Modeling

### **Basic ER Notation**
```
┌─────────────┐         ┌─────────────┐
│    User     │         │    Post     │
├─────────────┤         ├─────────────┤
│ id (PK)     │◄────────┤ user_id (FK)│
│ name        │         │ content     │
│ email       │         │ created_at  │
│ created_at  │         └─────────────┘
└─────────────┘
```

### **Relationship Types**

#### **One-to-One (1:1)**
```sql
-- User and UserProfile
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE user_profiles (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  bio TEXT,
  avatar_url VARCHAR(255),
  preferences JSONB
);
```

#### **One-to-Many (1:M)**
```sql
-- User and Posts
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

CREATE TABLE posts (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  title VARCHAR(200) NOT NULL,
  content TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### **Many-to-Many (M:M)**
```sql
-- Users and Tags (through Posts)
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

CREATE TABLE posts (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  title VARCHAR(200) NOT NULL,
  content TEXT
);

CREATE TABLE tags (
  id SERIAL PRIMARY KEY,
  name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE post_tags (
  post_id INTEGER REFERENCES posts(id),
  tag_id INTEGER REFERENCES tags(id),
  PRIMARY KEY (post_id, tag_id)
);
```

## 📊 Normalization

### **First Normal Form (1NF)**
- **Rule**: Each column contains atomic values
- **Example**: Split comma-separated values into separate rows

```sql
-- ❌ Bad: Violates 1NF
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  interests TEXT  -- "programming,music,travel"
);

-- ✅ Good: 1NF compliant
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100)
);

CREATE TABLE user_interests (
  user_id INTEGER REFERENCES users(id),
  interest VARCHAR(50),
  PRIMARY KEY (user_id, interest)
);
```

### **Second Normal Form (2NF)**
- **Rule**: 1NF + no partial dependencies on composite keys
- **Example**: Remove attributes that depend on part of the key

```sql
-- ❌ Bad: Violates 2NF
CREATE TABLE order_items (
  order_id INTEGER,
  product_id INTEGER,
  product_name VARCHAR(200),  -- Depends only on product_id
  quantity INTEGER,
  price DECIMAL(10,2),
  PRIMARY KEY (order_id, product_id)
);

-- ✅ Good: 2NF compliant
CREATE TABLE order_items (
  order_id INTEGER,
  product_id INTEGER,
  quantity INTEGER,
  price DECIMAL(10,2),
  PRIMARY KEY (order_id, product_id)
);

CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL
);
```

### **Third Normal Form (3NF)**
- **Rule**: 2NF + no transitive dependencies
- **Example**: Remove attributes that depend on non-key attributes

```sql
-- ❌ Bad: Violates 3NF
CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES users(id),
  user_city VARCHAR(100),  -- Depends on user_id, not order_id
  order_date TIMESTAMP,
  total_amount DECIMAL(10,2)
);

-- ✅ Good: 3NF compliant
CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES users(id),
  order_date TIMESTAMP,
  total_amount DECIMAL(10,2)
);

CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  city VARCHAR(100)
);
```

### **Boyce-Codd Normal Form (BCNF)**
- **Rule**: 3NF + every determinant is a candidate key
- **Example**: Handle overlapping candidate keys

```sql
-- ❌ Bad: Violates BCNF
CREATE TABLE course_enrollments (
  student_id INTEGER,
  course_id INTEGER,
  instructor_id INTEGER,
  semester VARCHAR(20),
  PRIMARY KEY (student_id, course_id, semester),
  UNIQUE (course_id, instructor_id, semester)
);

-- ✅ Good: BCNF compliant
CREATE TABLE course_offerings (
  course_id INTEGER,
  instructor_id INTEGER,
  semester VARCHAR(20),
  PRIMARY KEY (course_id, semester)
);

CREATE TABLE course_enrollments (
  student_id INTEGER,
  course_id INTEGER,
  semester VARCHAR(20),
  PRIMARY KEY (student_id, course_id, semester),
  FOREIGN KEY (course_id, semester) REFERENCES course_offerings(course_id, semester)
);
```

## 🎯 Practical Design Examples

### **E-commerce System**
```sql
-- Core entities
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  parent_id INTEGER REFERENCES categories(id)
);

CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL,
  category_id INTEGER REFERENCES categories(id),
  stock_quantity INTEGER DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES users(id),
  status VARCHAR(50) DEFAULT 'pending',
  total_amount DECIMAL(10,2) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
  order_id INTEGER REFERENCES orders(id),
  product_id INTEGER REFERENCES products(id),
  quantity INTEGER NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, product_id)
);
```

### **Social Media Platform**
```sql
-- User management
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  bio TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES users(id),
  content TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE comments (
  id SERIAL PRIMARY KEY,
  post_id INTEGER REFERENCES posts(id),
  user_id INTEGER REFERENCES users(id),
  content TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_relationships (
  follower_id INTEGER REFERENCES users(id),
  following_id INTEGER REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (follower_id, following_id)
);

CREATE TABLE post_likes (
  post_id INTEGER REFERENCES posts(id),
  user_id INTEGER REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id)
);
```

## 🚀 Design Best Practices

### **1. Naming Conventions**
```sql
-- Use descriptive names
CREATE TABLE user_accounts (  -- Not just 'users'
  account_id SERIAL PRIMARY KEY,  -- Not just 'id'
  email_address VARCHAR(255),     -- Not just 'email'
  account_created_at TIMESTAMP    -- Not just 'created_at'
);

-- Use consistent prefixes
CREATE TABLE tbl_users (          -- Table prefix
CREATE TABLE vw_user_summary (    -- View prefix
CREATE TABLE idx_users_email (    -- Index prefix
```

### **2. Data Types**
```sql
-- Choose appropriate data types
CREATE TABLE users (
  id SERIAL PRIMARY KEY,           -- Auto-incrementing integer
  email VARCHAR(255) UNIQUE,       -- Variable-length string
  age SMALLINT CHECK (age > 0),    -- Small integer with constraint
  balance DECIMAL(10,2),           -- Fixed-point decimal
  is_active BOOLEAN DEFAULT true,  -- Boolean with default
  created_at TIMESTAMP             -- Timestamp for audit trail
);
```

### **3. Constraints and Validation**
```sql
-- Add appropriate constraints
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  price DECIMAL(10,2) CHECK (price > 0),
  category_id INTEGER REFERENCES categories(id),
  stock_quantity INTEGER DEFAULT 0 CHECK (stock_quantity >= 0),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## 📚 Learning Resources

### **Books**
- "Database Design for Mere Mortals" by Michael Hernandez
- "Database Design" by Ryan Stephens and Ron Plew
- "Beginning Database Design" by Clare Churcher

### **Online Tools**
- **ER Diagramming**: dbdiagram.io, Lucidchart, Draw.io
- **Database Design**: MySQL Workbench, pgAdmin, DBeaver

### **Practice Projects**
1. **Personal Finance Tracker**: Users, accounts, transactions, categories
2. **Library Management**: Books, authors, members, loans
3. **Restaurant Management**: Menu items, orders, tables, staff

## 🚀 Getting Started

### **Week 1: ER Modeling**
- Learn basic ER notation
- Practice simple entity relationships
- Draw diagrams for small systems

### **Week 2: Normalization**
- Understand 1NF, 2NF, 3NF
- Practice identifying violations
- Normalize sample tables

### **Week 3: Schema Design**
- Design complete database schemas
- Implement relationships and constraints
- Create sample data

### **Week 4: Advanced Concepts**
- Learn BCNF and 4NF
- Practice denormalization strategies
- Optimize for performance

---

## 🎉 Ready to Design Databases?

Start with simple models and build up to complex systems. Remember:

- **Plan First**: Design before implementing
- **Normalize Wisely**: Balance normalization with performance
- **Think Relationships**: Understand how data connects
- **Practice Regularly**: Design schemas for real scenarios

**Happy database designing! 🏗️✨**

---

*Last updated: [Current Date] | [Your Name]*
