# 🔍 NoSQL Databases

## 🎯 Learning Objectives

Master NoSQL database concepts and technologies:
- **Document Stores**: MongoDB, CouchDB, and document modeling
- **Key-Value Stores**: Redis, DynamoDB, and caching strategies
- **Graph Databases**: Neo4j, ArangoDB, and relationship modeling
- **Column Stores**: Cassandra, HBase, and time-series data

## 🗂️ NoSQL Database Types

### **1. Document Stores**

#### **MongoDB - Document Database**
```javascript
// MongoDB document example
{
  "_id": ObjectId("507f1f77bcf86cd799439011"),
  "user_id": 12345,
  "name": "John Doe",
  "email": "john@example.com",
  "profile": {
    "age": 30,
    "location": "New York",
    "interests": ["programming", "music", "travel"]
  },
  "orders": [
    {
      "order_id": "ORD001",
      "date": ISODate("2023-01-15"),
      "total": 99.99,
      "items": [
        {"product_id": "PROD001", "quantity": 2, "price": 49.99}
      ]
    }
  ],
  "created_at": ISODate("2023-01-01"),
  "updated_at": ISODate("2023-01-15")
}
```

#### **MongoDB Operations**
```javascript
// Insert document
db.users.insertOne({
  name: "Jane Smith",
  email: "jane@example.com",
  age: 25
});

// Find documents
db.users.find({ age: { $gte: 25 } });

// Update document
db.users.updateOne(
  { email: "jane@example.com" },
  { $set: { age: 26 } }
);

// Aggregation pipeline
db.orders.aggregate([
  { $match: { status: "completed" } },
  { $group: { 
    _id: "$user_id", 
    total_spent: { $sum: "$total" } 
  }},
  { $sort: { total_spent: -1 } }
]);
```

#### **Document Modeling Best Practices**
```javascript
// Good: Embed related data for one-to-few relationships
{
  "user_id": 123,
  "name": "John Doe",
  "addresses": [
    {
      "type": "home",
      "street": "123 Main St",
      "city": "New York"
    },
    {
      "type": "work",
      "street": "456 Business Ave",
      "city": "New York"
    }
  ]
}

// Good: Reference for one-to-many relationships
{
  "user_id": 123,
  "name": "John Doe",
  "order_ids": ["ORD001", "ORD002", "ORD003"]
}
```

### **2. Key-Value Stores**

#### **Redis - In-Memory Key-Value Store**
```bash
# Basic operations
SET user:123 "John Doe"
GET user:123
DEL user:123

# Expiration
SET session:abc123 "user_data" EX 3600
TTL session:abc123

# Lists
LPUSH notifications:user123 "New message"
LRANGE notifications:user123 0 -1

# Sets
SADD user:123:followers "user456" "user789"
SMEMBERS user:123:followers

# Hashes
HSET user:123 name "John Doe" age "30" email "john@example.com"
HGETALL user:123
```

#### **Redis Use Cases**
```javascript
// Caching user data
const getUser = async (userId) => {
  // Try to get from cache first
  const cachedUser = await redis.get(`user:${userId}`);
  if (cachedUser) {
    return JSON.parse(cachedUser);
  }
  
  // Fetch from database
  const user = await db.users.findById(userId);
  
  // Cache for 1 hour
  await redis.setex(`user:${userId}`, 3600, JSON.stringify(user));
  
  return user;
};

// Rate limiting
const checkRateLimit = async (userId, limit = 100, window = 3600) => {
  const key = `rate_limit:${userId}`;
  const current = await redis.incr(key);
  
  if (current === 1) {
    await redis.expire(key, window);
  }
  
  return current <= limit;
};
```

#### **DynamoDB - AWS Key-Value Store**
```javascript
// DynamoDB document structure
{
  "user_id": "12345",
  "email": "john@example.com",
  "name": "John Doe",
  "profile": {
    "age": 30,
    "location": "New York"
  },
  "created_at": "2023-01-01T00:00:00Z"
}

// DynamoDB operations
const AWS = require('aws-sdk');
const dynamodb = new AWS.DynamoDB.DocumentClient();

// Put item
await dynamodb.put({
  TableName: 'Users',
  Item: {
    user_id: '12345',
    email: 'john@example.com',
    name: 'John Doe'
  }
}).promise();

// Get item
const result = await dynamodb.get({
  TableName: 'Users',
  Key: { user_id: '12345' }
}).promise();
```

### **3. Graph Databases**

#### **Neo4j - Graph Database**
```cypher
// Create nodes and relationships
CREATE (john:User {name: 'John Doe', age: 30})
CREATE (jane:User {name: 'Jane Smith', age: 25})
CREATE (john)-[:FOLLOWS]->(jane)
CREATE (john)-[:LIKES]->(post:Post {content: 'Hello World'})
CREATE (jane)-[:LIKES]->(post)

// Find relationships
MATCH (user:User)-[:FOLLOWS]->(followed:User)
WHERE user.name = 'John Doe'
RETURN user.name, followed.name;

// Complex graph queries
MATCH (user:User)-[:FOLLOWS]->(followed:User)-[:LIKES]->(post:Post)
WHERE user.name = 'John Doe'
RETURN user.name, followed.name, post.content;

// Path finding
MATCH path = (john:User {name: 'John Doe'})-[:FOLLOWS*1..3]->(distant:User)
RETURN john.name, distant.name, length(path) as distance;
```

#### **Graph Database Use Cases**
```cypher
// Social network recommendations
MATCH (user:User {id: '123'})-[:FOLLOWS]->(followed:User)-[:FOLLOWS]->(suggested:User)
WHERE NOT (user)-[:FOLLOWS]->(suggested)
AND user.id <> suggested.id
RETURN suggested.name, suggested.id
ORDER BY count(followed) DESC
LIMIT 10;

// Fraud detection
MATCH (user:User)-[:TRANSACTION]->(tx:Transaction)
WHERE tx.amount > 10000
MATCH (user)-[:TRANSACTION*1..5]->(suspicious:Transaction)
WHERE suspicious.amount > 5000
RETURN user.id, collect(suspicious.id) as suspicious_transactions;
```

### **4. Column Stores**

#### **Apache Cassandra - Distributed Column Store**
```sql
-- Cassandra table design
CREATE TABLE users (
  user_id uuid,
  email text,
  name text,
  age int,
  created_at timestamp,
  PRIMARY KEY (user_id)
);

CREATE TABLE user_posts (
  user_id uuid,
  post_id uuid,
  title text,
  content text,
  created_at timestamp,
  tags set<text>,
  PRIMARY KEY (user_id, created_at, post_id)
) WITH CLUSTERING ORDER BY (created_at DESC, post_id ASC);

-- Insert data
INSERT INTO users (user_id, email, name, age, created_at)
VALUES (uuid(), 'john@example.com', 'John Doe', 30, toTimestamp(now()));

-- Query data
SELECT * FROM users WHERE user_id = 123e4567-e89b-12d3-a456-426614174000;
SELECT * FROM user_posts WHERE user_id = 123e4567-e89b-12d3-a456-426614174000;
```

#### **Time-Series Data with Cassandra**
```sql
-- Sensor data table
CREATE TABLE sensor_readings (
  sensor_id text,
  timestamp timestamp,
  temperature double,
  humidity double,
  pressure double,
  PRIMARY KEY (sensor_id, timestamp)
) WITH CLUSTERING ORDER BY (timestamp DESC);

-- Insert sensor reading
INSERT INTO sensor_readings (sensor_id, timestamp, temperature, humidity, pressure)
VALUES ('SENSOR001', toTimestamp(now()), 23.5, 65.2, 1013.25);

-- Query recent readings
SELECT * FROM sensor_readings 
WHERE sensor_id = 'SENSOR001' 
AND timestamp > toTimestamp(now() - 1h);
```

## 🏗️ Data Modeling Patterns

### **1. Document Store Patterns**

#### **Embedding vs Referencing**
```javascript
// Embedding: Good for one-to-few, rarely changing data
{
  "user_id": 123,
  "name": "John Doe",
  "profile": {
    "age": 30,
    "location": "New York",
    "preferences": {
      "theme": "dark",
      "language": "en"
    }
  }
}

// Referencing: Good for one-to-many, frequently changing data
{
  "user_id": 123,
  "name": "John Doe",
  "post_ids": ["POST001", "POST002", "POST003"]
}
```

#### **Denormalization Strategies**
```javascript
// Denormalize frequently accessed data
{
  "order_id": "ORD001",
  "user": {
    "id": 123,
    "name": "John Doe",
    "email": "john@example.com"
  },
  "items": [
    {
      "product_id": "PROD001",
      "name": "Laptop",
      "price": 999.99,
      "category": "Electronics"
    }
  ]
}
```

### **2. Graph Database Patterns**

#### **Node Types and Properties**
```cypher
// User node with properties
(:User {id: '123', name: 'John Doe', email: 'john@example.com'})

// Post node with properties
(:Post {id: 'POST001', content: 'Hello World', created_at: '2023-01-01'})

// Relationship with properties
(:User)-[:LIKES {timestamp: '2023-01-01'}]->(:Post)
```

#### **Relationship Types**
```cypher
// Social relationships
(:User)-[:FOLLOWS]->(:User)
(:User)-[:FRIENDS_WITH]->(:User)
(:User)-[:BLOCKS]->(:User)

// Content relationships
(:User)-[:POSTS]->(:Post)
(:User)-[:LIKES]->(:Post)
(:User)-[:COMMENTS_ON]->(:Post)
```

### **3. Column Store Patterns**

#### **Wide Row Design**
```sql
-- Store user data in wide rows
CREATE TABLE user_data (
  user_id text,
  data_type text,
  data_key text,
  data_value text,
  timestamp timestamp,
  PRIMARY KEY (user_id, data_type, data_key)
);

-- Insert different types of data
INSERT INTO user_data (user_id, data_type, data_key, data_value, timestamp)
VALUES ('123', 'profile', 'name', 'John Doe', toTimestamp(now()));

INSERT INTO user_data (user_id, data_type, data_key, data_value, timestamp)
VALUES ('123', 'profile', 'age', '30', toTimestamp(now()));

INSERT INTO user_data (user_id, data_type, data_key, data_value, timestamp)
VALUES ('123', 'preferences', 'theme', 'dark', toTimestamp(now()));
```

## 🚀 Performance and Scaling

### **1. Caching Strategies**

#### **Redis Caching Patterns**
```javascript
// Cache-aside pattern
const getUser = async (userId) => {
  // Check cache first
  const cached = await redis.get(`user:${userId}`);
  if (cached) return JSON.parse(cached);
  
  // Fetch from database
  const user = await db.users.findById(userId);
  
  // Cache for future requests
  await redis.setex(`user:${userId}`, 3600, JSON.stringify(user));
  return user;
};

// Write-through pattern
const updateUser = async (userId, updates) => {
  // Update database
  const user = await db.users.findByIdAndUpdate(userId, updates, { new: true });
  
  // Update cache
  await redis.setex(`user:${userId}`, 3600, JSON.stringify(user));
  return user;
};
```

### **2. Sharding and Partitioning**

#### **MongoDB Sharding**
```javascript
// Enable sharding on database
sh.enableSharding("mydb");

// Shard collection by user_id
sh.shardCollection("mydb.users", { "user_id": 1 });

// Add shards
sh.addShard("shard1.example.com:27017");
sh.addShard("shard2.example.com:27017");
```

#### **Cassandra Partitioning**
```sql
-- Partition by user_id for even distribution
CREATE TABLE user_posts (
  user_id text,
  post_id uuid,
  title text,
  content text,
  created_at timestamp,
  PRIMARY KEY (user_id, created_at, post_id)
) WITH CLUSTERING ORDER BY (created_at DESC, post_id ASC);
```

## 🎯 Use Case Examples

### **1. E-commerce Platform**
```javascript
// MongoDB document for product catalog
{
  "_id": ObjectId("507f1f77bcf86cd799439011"),
  "product_id": "PROD001",
  "name": "Gaming Laptop",
  "category": "Electronics",
  "brand": "GamingTech",
  "price": 1299.99,
  "variants": [
    {
      "sku": "PROD001-8GB",
      "ram": "8GB",
      "storage": "256GB SSD",
      "price": 1299.99
    },
    {
      "sku": "PROD001-16GB",
      "ram": "16GB",
      "storage": "512GB SSD",
      "price": 1499.99
    }
  ],
  "reviews": [
    {
      "user_id": 123,
      "rating": 5,
      "comment": "Great performance!",
      "date": ISODate("2023-01-15")
    }
  ]
}
```

### **2. Social Media Platform**
```cypher
// Neo4j social graph
CREATE (john:User {id: '123', name: 'John Doe'})
CREATE (jane:User {id: '456', name: 'Jane Smith'})
CREATE (post:Post {id: 'POST001', content: 'Hello World'})

CREATE (john)-[:POSTS]->(post)
CREATE (jane)-[:LIKES]->(post)
CREATE (john)-[:FOLLOWS]->(jane)

// Find posts from followed users
MATCH (user:User {id: '123'})-[:FOLLOWS]->(followed:User)-[:POSTS]->(post:Post)
RETURN user.name, followed.name, post.content
ORDER BY post.created_at DESC;
```

## 📚 Learning Resources

### **Document Stores**
- **MongoDB**: [MongoDB University](https://university.mongodb.com/)
- **CouchDB**: [CouchDB Documentation](https://docs.couchdb.org/)

### **Key-Value Stores**
- **Redis**: [Redis University](https://university.redis.com/)
- **DynamoDB**: [AWS DynamoDB Documentation](https://docs.aws.amazon.com/dynamodb/)

### **Graph Databases**
- **Neo4j**: [Neo4j GraphAcademy](https://graphacademy.neo4j.com/)
- **ArangoDB**: [ArangoDB Tutorials](https://www.arangodb.com/learn/)

### **Column Stores**
- **Cassandra**: [Apache Cassandra Documentation](https://cassandra.apache.org/doc/)
- **HBase**: [Apache HBase Documentation](https://hbase.apache.org/book.html)

## 🚀 Getting Started

### **Week 1: Document Stores**
- Set up MongoDB locally
- Learn basic CRUD operations
- Practice document modeling

### **Week 2: Key-Value Stores**
- Install Redis
- Learn data structures and commands
- Implement caching patterns

### **Week 3: Graph Databases**
- Set up Neo4j
- Learn Cypher query language
- Model social relationships

### **Week 4: Column Stores**
- Install Cassandra
- Learn table design principles
- Practice time-series data modeling

---

## 🎉 Ready to Explore NoSQL?

Choose a database type that matches your use case and start building! Remember:

- **Choose Wisely**: Each NoSQL type has specific strengths
- **Model Carefully**: Data modeling is crucial for performance
- **Scale Thoughtfully**: Plan for growth from the beginning
- **Practice Regularly**: Build real applications to learn

**Happy NoSQL learning! 🔍✨**

---

*Last updated: [Current Date] | [Your Name]*
