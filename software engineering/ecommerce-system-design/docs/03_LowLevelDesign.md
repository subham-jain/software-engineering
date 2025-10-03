# 🔧 **Low-Level Design (LLD): E-Commerce System Implementation**

## 🎯 **Component-Level Design**

This document provides detailed implementation specifications for each microservice and component in our e-commerce system.

## 🏗️ **Microservices Detailed Design**

### **1. User Service Architecture**

```
┌─────────────────────────────────────────────────────────────────┐
│                        USER SERVICE                            │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐              │
│  │ Auth Module │ │Profile Module│ │Address Module│              │
│  └─────────────┘ └─────────────┘ └─────────────┘              │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐              │
│  │Session Mgmt │ │Permission   │ │Validation   │              │
│  └─────────────┘ └─────────────┘ └─────────────┘              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │   DATABASES     │
                    ├─────────────────┤
                    │ MySQL (Users)   │
                    │ Redis (Sessions)│
                    └─────────────────┘
```

**Key Components:**
- **Authentication Module:** JWT token generation, OAuth integration
- **Profile Management:** User CRUD operations, preferences
- **Session Management:** Redis-based session storage
- **Permission System:** RBAC implementation

**Database Schema:**
```sql
-- Users table
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    is_verified BOOLEAN DEFAULT FALSE,
    status ENUM('active', 'inactive', 'suspended') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_status (status)
);

-- User addresses
CREATE TABLE user_addresses (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    address_type ENUM('home', 'work', 'other'),
    street_address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    is_default BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

### **2. Product Service Architecture**

```
┌─────────────────────────────────────────────────────────────────┐
│                      PRODUCT SERVICE                           │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐              │
│  │Catalog Mgmt │ │Category Mgmt│ │Media Mgmt   │              │
│  └─────────────┘ └─────────────┘ └─────────────┘              │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐              │
│  │Pricing Mgmt │ │Variant Mgmt │ │Search Index │              │
│  └─────────────┘ └─────────────┘ └─────────────┘              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │   DATABASES     │
                    ├─────────────────┤
                    │ MySQL (Products)│
                    │MongoDB (Reviews)│
                    │Elasticsearch    │
                    └─────────────────┘
```

**Database Schema:**
```sql
-- Products table
CREATE TABLE products (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    sku VARCHAR(100) UNIQUE,
    category_id BIGINT,
    brand VARCHAR(100),
    base_price DECIMAL(10,2) NOT NULL,
    sale_price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    weight DECIMAL(8,3),
    dimensions JSON,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- Product variants
CREATE TABLE product_variants (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    variant_type VARCHAR(50), -- size, color, etc.
    variant_value VARCHAR(100),
    price_adjustment DECIMAL(10,2) DEFAULT 0,
    sku VARCHAR(100) UNIQUE,
    stock_quantity INT DEFAULT 0,
    FOREIGN KEY (product_id) REFERENCES products(id)
);
```

### **3. Order Service Architecture**

```
┌─────────────────────────────────────────────────────────────────┐
│                       ORDER SERVICE                            │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐              │
│  │Order Mgmt   │ │Cart Mgmt    │ │Fulfillment  │              │
│  └─────────────┘ └─────────────┘ └─────────────┘              │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┘              │
│  │Tracking     │ │Returns      │ │Analytics   │              │
│  └─────────────┘ └─────────────┘ └─────────────┘              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │   DATABASES     │
                    ├─────────────────┤
                    │ MySQL (Orders)  │
                    │ Redis (Cart)    │
                    └─────────────────┘
```

**Database Schema:**
```sql
-- Orders table
CREATE TABLE orders (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    order_number VARCHAR(50) UNIQUE,
    status ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled'),
    total_amount DECIMAL(10,2) NOT NULL,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    shipping_amount DECIMAL(10,2) DEFAULT 0,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    shipping_address_id BIGINT,
    billing_address_id BIGINT,
    payment_status ENUM('pending', 'paid', 'failed', 'refunded'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Order items
CREATE TABLE order_items (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    variant_id BIGINT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);
```

## 🔄 **Service Communication Patterns**

### **1. Synchronous Communication (REST APIs)**

```typescript
// User Service API
interface UserServiceAPI {
  // Authentication
  POST /auth/register: RegisterUserRequest → UserResponse
  POST /auth/login: LoginRequest → AuthResponse
  POST /auth/refresh: RefreshTokenRequest → AuthResponse
  
  // User Management
  GET /users/{id}: GetUserRequest → UserResponse
  PUT /users/{id}: UpdateUserRequest → UserResponse
  DELETE /users/{id}: DeleteUserRequest → SuccessResponse
  
  // Profile Management
  GET /users/{id}/profile: GetProfileRequest → ProfileResponse
  PUT /users/{id}/profile: UpdateProfileRequest → ProfileResponse
  GET /users/{id}/addresses: GetAddressesRequest → AddressListResponse
}

// Product Service API
interface ProductServiceAPI {
  // Product Management
  GET /products: GetProductsRequest → ProductListResponse
  GET /products/{id}: GetProductRequest → ProductResponse
  POST /products: CreateProductRequest → ProductResponse
  PUT /products/{id}: UpdateProductRequest → ProductResponse
  DELETE /products/{id}: DeleteProductRequest → SuccessResponse
  
  // Search & Discovery
  GET /products/search: SearchProductsRequest → SearchResponse
  GET /products/recommendations: GetRecommendationsRequest → ProductListResponse
}
```

### **2. Asynchronous Communication (Message Queues)**

```typescript
// Event-driven communication
interface OrderEvents {
  // Order created event
  OrderCreatedEvent: {
    orderId: string;
    userId: string;
    totalAmount: number;
    items: OrderItem[];
    timestamp: Date;
  };
  
  // Payment processed event
  PaymentProcessedEvent: {
    orderId: string;
    paymentId: string;
    amount: number;
    status: PaymentStatus;
    timestamp: Date;
  };
  
  // Order shipped event
  OrderShippedEvent: {
    orderId: string;
    trackingNumber: string;
    estimatedDelivery: Date;
    timestamp: Date;
  };
}
```

## 🗄️ **Database Design Patterns**

### **1. Sharding Strategy**

```sql
-- User sharding by user_id
-- Shard 1: Users 1-1,000,000
-- Shard 2: Users 1,000,001-2,000,000
-- Shard 3: Users 2,000,001-3,000,000

-- Product sharding by category_id
-- Shard 1: Electronics (category_id 1-100)
-- Shard 2: Clothing (category_id 101-200)
-- Shard 3: Books (category_id 201-300)

-- Order sharding by date
-- Shard 1: 2023 orders
-- Shard 2: 2024 orders
-- Shard 3: 2025 orders
```

### **2. Read Replicas**

```sql
-- Primary database for writes
-- Read replica 1: North America region
-- Read replica 2: Europe region
-- Read replica 3: Asia region

-- Connection string examples
-- Primary: mysql-primary.ecommerce.com:3306
-- Replica 1: mysql-replica-na.ecommerce.com:3306
-- Replica 2: mysql-replica-eu.ecommerce.com:3306
-- Replica 3: mysql-replica-asia.ecommerce.com:3306
```

## 🔒 **Security Implementation**

### **1. JWT Token Structure**

```typescript
interface JWTPayload {
  userId: string;
  email: string;
  roles: string[];
  permissions: string[];
  iat: number; // issued at
  exp: number; // expiration
  jti: string; // JWT ID
}

// Token validation middleware
const validateToken = (req: Request, res: Response, next: NextFunction) => {
  const token = req.headers.authorization?.split(' ')[1];
  
  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }
  
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({ error: 'Invalid token' });
  }
};
```

### **2. Rate Limiting**

```typescript
// Redis-based rate limiting
const rateLimiter = {
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: 'Too many requests from this IP',
  standardHeaders: true,
  legacyHeaders: false,
  store: new RedisStore({
    client: redisClient,
    prefix: 'rate_limit:'
  })
};
```

## 📊 **Caching Strategy**

### **1. Multi-Level Caching**

```typescript
// Application-level caching
class CacheManager {
  private redis: Redis;
  private localCache: Map<string, any>;
  
  async get(key: string): Promise<any> {
    // Check local cache first
    if (this.localCache.has(key)) {
      return this.localCache.get(key);
    }
    
    // Check Redis cache
    const value = await this.redis.get(key);
    if (value) {
      // Store in local cache
      this.localCache.set(key, JSON.parse(value));
      return JSON.parse(value);
    }
    
    return null;
  }
  
  async set(key: string, value: any, ttl: number = 3600): Promise<void> {
    // Store in both caches
    this.localCache.set(key, value);
    await this.redis.setex(key, ttl, JSON.stringify(value));
  }
}
```

### **2. Cache Invalidation**

```typescript
// Cache invalidation patterns
class CacheInvalidator {
  // Invalidate product cache when product is updated
  async invalidateProductCache(productId: string): Promise<void> {
    const keys = [
      `product:${productId}`,
      `product:${productId}:reviews`,
      `product:${productId}:variants`
    ];
    
    await Promise.all(keys.map(key => this.redis.del(key)));
  }
  
  // Invalidate user cache when user is updated
  async invalidateUserCache(userId: string): Promise<void> {
    const keys = [
      `user:${userId}`,
      `user:${userId}:profile`,
      `user:${userId}:orders`
    ];
    
    await Promise.all(keys.map(key => this.redis.del(key)));
  }
}
```

## 🚀 **Performance Optimization**

### **1. Database Query Optimization**

```sql
-- Optimized product search query
SELECT p.*, c.name as category_name, AVG(r.rating) as avg_rating
FROM products p
LEFT JOIN categories c ON p.category_id = c.id
LEFT JOIN reviews r ON p.id = r.product_id
WHERE p.is_active = TRUE
  AND (p.name LIKE ? OR p.description LIKE ?)
  AND p.category_id = ?
  AND p.base_price BETWEEN ? AND ?
GROUP BY p.id
HAVING avg_rating >= ?
ORDER BY 
  CASE WHEN p.name LIKE ? THEN 1 ELSE 2 END,
  p.created_at DESC
LIMIT 20 OFFSET ?;

-- Indexes for optimization
CREATE INDEX idx_products_search ON products(is_active, category_id, base_price, created_at);
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_reviews_product_rating ON reviews(product_id, rating);
```

### **2. Connection Pooling**

```typescript
// Database connection pool configuration
const dbConfig = {
  host: process.env.DB_HOST,
  port: parseInt(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  connectionLimit: 20,
  acquireTimeout: 60000,
  timeout: 60000,
  reconnect: true,
  charset: 'utf8mb4'
};

// Create connection pool
const pool = mysql.createPool(dbConfig);

// Use connection pool
const executeQuery = async (query: string, params: any[]): Promise<any> => {
  return new Promise((resolve, reject) => {
    pool.getConnection((err, connection) => {
      if (err) {
        reject(err);
        return;
      }
      
      connection.query(query, params, (error, results) => {
        connection.release();
        
        if (error) {
          reject(error);
        } else {
          resolve(results);
        }
      });
    });
  });
};
```

## 🔍 **Monitoring & Observability**

### **1. Application Metrics**

```typescript
// Performance monitoring
class MetricsCollector {
  private metrics: Map<string, number> = new Map();
  
  // Record API response time
  recordResponseTime(endpoint: string, responseTime: number): void {
    const key = `api.response_time.${endpoint}`;
    this.metrics.set(key, responseTime);
    
    // Send to monitoring system
    this.sendMetric(key, responseTime);
  }
  
  // Record database query time
  recordQueryTime(query: string, executionTime: number): void {
    const key = `db.query_time.${query}`;
    this.metrics.set(key, executionTime);
    
    // Send to monitoring system
    this.sendMetric(key, executionTime);
  }
  
  // Record cache hit/miss ratio
  recordCacheHit(cacheKey: string, hit: boolean): void {
    const key = `cache.${hit ? 'hit' : 'miss'}.${cacheKey}`;
    this.metrics.set(key, (this.metrics.get(key) || 0) + 1);
  }
}
```

### **2. Distributed Tracing**

```typescript
// Request tracing across services
class RequestTracer {
  private traceId: string;
  private spanId: string;
  
  constructor() {
    this.traceId = this.generateTraceId();
    this.spanId = this.generateSpanId();
  }
  
  // Add tracing headers to outgoing requests
  addTracingHeaders(headers: any): any {
    return {
      ...headers,
      'X-Trace-ID': this.traceId,
      'X-Span-ID': this.spanId,
      'X-Parent-Span-ID': this.spanId
    };
  }
  
  // Log trace information
  logTrace(service: string, operation: string, duration: number): void {
    console.log(JSON.stringify({
      traceId: this.traceId,
      spanId: this.spanId,
      service,
      operation,
      duration,
      timestamp: new Date().toISOString()
    }));
  }
}
```

---

## 🎉 **LLD Summary**

This low-level design provides the implementation details for:

- ✅ **Service Architecture:** Detailed microservice design
- ✅ **Database Schemas:** Complete table structures
- ✅ **API Specifications:** RESTful API definitions
- ✅ **Security Implementation:** Authentication and authorization
- ✅ **Performance Optimization:** Caching and query optimization
- ✅ **Monitoring:** Metrics collection and distributed tracing

**Next Step:** Implement the actual code based on these specifications! 🚀
