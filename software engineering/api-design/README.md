# API Design & Development

## 🌐 API Types

### **REST APIs**
- **Principles**: Stateless, cacheable, uniform interface
- **HTTP Methods**: GET, POST, PUT, DELETE, PATCH
- **Status Codes**: 200, 201, 400, 401, 404, 500
- **Best For**: CRUD operations, resource-based operations

### **GraphQL APIs**
- **Principles**: Single endpoint, flexible queries, strong typing
- **Operations**: Query, Mutation, Subscription
- **Best For**: Complex data fetching, mobile apps, real-time updates

### **gRPC APIs**
- **Principles**: Protocol Buffers, HTTP/2, bidirectional streaming
- **Best For**: Microservices, high-performance, real-time communication

## 🏗️ API Design Principles

### **RESTful Design**
```
GET    /api/users          # List users
GET    /api/users/{id}     # Get specific user
POST   /api/users          # Create user
PUT    /api/users/{id}     # Update user (full)
PATCH  /api/users/{id}     # Update user (partial)
DELETE /api/users/{id}     # Delete user
```

### **Resource Naming**
- Use nouns, not verbs
- Use plural for collections
- Use lowercase with hyphens
- Examples:
  - ✅ `/api/users`
  - ✅ `/api/user-profiles`
  - ❌ `/api/getUsers`
  - ❌ `/api/user_profile`

## 🔐 Authentication & Authorization

### **Authentication Methods**
1. **API Keys**: Simple, good for public APIs
2. **JWT Tokens**: Stateless, good for web/mobile apps
3. **OAuth 2.0**: Industry standard, good for third-party access
4. **Basic Auth**: Simple, use with HTTPS only

### **Authorization Patterns**
- **RBAC**: Role-Based Access Control
- **ABAC**: Attribute-Based Access Control
- **JWT Claims**: Include permissions in token

## 📊 API Documentation

### **OpenAPI/Swagger**
```yaml
openapi: 3.0.0
info:
  title: User Management API
  version: 1.0.0
paths:
  /users:
    get:
      summary: List users
      parameters:
        - name: page
          in: query
          schema:
            type: integer
      responses:
        '200':
          description: List of users
```

### **Documentation Best Practices**
- Include examples for all endpoints
- Document error responses
- Provide SDKs in multiple languages
- Interactive testing (Swagger UI)

## 🚀 Performance & Scalability

### **Caching Strategies**
- **HTTP Caching**: ETags, Cache-Control headers
- **Application Caching**: Redis, Memcached
- **CDN Caching**: For static resources

### **Rate Limiting**
- **Token Bucket**: Smooth rate limiting
- **Fixed Window**: Simple but can cause bursts
- **Sliding Window**: Better distribution

### **Pagination**
```json
{
  "data": [...],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 100,
    "hasNext": true
  }
}
```

## 🧪 Testing APIs

### **Testing Tools**
- **Postman**: Manual testing, collections
- **Insomnia**: Alternative to Postman
- **Newman**: CLI for Postman collections
- **RestAssured**: Java testing library
- **Supertest**: Node.js testing library

### **Test Types**
- **Unit Tests**: Test individual functions
- **Integration Tests**: Test API endpoints
- **Contract Tests**: Verify API contracts
- **Load Tests**: Performance testing

## 📈 Monitoring & Observability

### **Key Metrics**
- Response time (p50, p95, p99)
- Throughput (requests per second)
- Error rate
- Availability (uptime)

### **Tools**
- **APM**: New Relic, Datadog, AppDynamics
- **Logging**: ELK Stack, Splunk
- **Tracing**: Jaeger, Zipkin

## 🎯 Getting Started

### **Week 1: REST Basics**
- Design your first API
- Implement basic CRUD operations
- Add proper status codes

### **Week 2: Authentication**
- Implement JWT authentication
- Add role-based authorization
- Secure your endpoints

### **Week 3: Documentation**
- Create OpenAPI specification
- Add comprehensive examples
- Set up interactive docs

---
*Good API design is invisible to users but makes developers happy.*
