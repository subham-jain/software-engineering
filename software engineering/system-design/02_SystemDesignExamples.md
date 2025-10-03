# 🎯 **System Design Examples: Interview Solutions**

## 🚀 **Example 1: URL Shortener (Bit.ly Clone)**

### **Requirements**
- Generate short URLs from long URLs
- Redirect short URLs to original URLs
- Track click analytics
- Handle millions of URLs

### **Scale Estimation**
- 100M URLs stored
- 500M redirects per day
- 5K URL creations per second
- 6K redirects per second

### **High-Level Design**
```
Client → Load Balancer → API Gateway → URL Service
                           ↓              ↓
                        Cache (Redis)   Database (MySQL)
                           ↓              ↓
                     Analytics Service
```

### **Key Components**
1. **URL Generation Service:** Create short URLs using base62 encoding
2. **Redirect Service:** Handle URL redirections with caching
3. **Analytics Service:** Track clicks and metrics
4. **Cache Layer:** Store frequently accessed URLs
5. **Database:** Persistent storage with sharding

### **Database Schema**
```sql
CREATE TABLE urls (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    short_code VARCHAR(10) UNIQUE NOT NULL,
    long_url TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NULL,
    INDEX idx_short_code (short_code)
);

CREATE TABLE url_clicks (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    url_id BIGINT NOT NULL,
    ip_address VARCHAR(45),
    clicked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_url_id (url_id)
);
```

### **Scalability Considerations**
- **Database Sharding:** Hash-based sharding by short_code
- **Caching Strategy:** Redis with TTL for hot URLs
- **Load Balancing:** Round Robin for creation, IP Hash for redirects

---

## 💬 **Example 2: Real-Time Chat System**

### **Requirements**
- Real-time messaging between users
- Group chat support
- Message persistence
- Online/offline status

### **Scale Estimation**
- 100M users
- 50M daily active users
- 1M concurrent connections
- 10M messages per second

### **High-Level Design**
```
Client → Load Balancer → WebSocket Gateway → Chat Service
                           ↓                    ↓
                        User Service      Message Queue
                           ↓                    ↓
                     Database (MongoDB)   Analytics
```

### **Key Components**
1. **WebSocket Gateway:** Manage real-time connections
2. **Chat Service:** Handle message routing and delivery
3. **User Service:** Manage user profiles and status
4. **Message Queue:** Handle high-volume messaging
5. **Database:** Store messages and user data

### **Database Schema (MongoDB)**
```javascript
// Users collection
{
  _id: ObjectId,
  username: String,
  status: String, // online, offline, away
  last_seen: Date
}

// Messages collection
{
  _id: ObjectId,
  sender_id: ObjectId,
  recipient_id: ObjectId,
  content: String,
  timestamp: Date,
  delivery_status: String
}
```

### **Scalability Considerations**
- **WebSocket Scaling:** Redis pub/sub for cross-server communication
- **Message Queue:** RabbitMQ for offline message delivery
- **Database:** MongoDB sharding for message storage

---

## 📱 **Example 3: Social Media Platform**

### **Requirements**
- User registration and authentication
- Post creation (text, images, videos)
- Follow/unfollow users
- News feed generation
- Like and comment on posts

### **Scale Estimation**
- 500M users
- 100M daily active users
- 10M posts per day
- 100M likes per day

### **High-Level Design**
```
Client → CDN → Load Balancer → API Gateway → Services
                                    ↓
                            ┌─────────────┐
                            │ Feed Service│
                            │ User Service│
                            │ Media Service│
                            └─────────────┘
                                    ↓
                            Cache + Database
```

### **Key Components**
1. **Feed Service:** Generate personalized news feeds
2. **User Service:** Manage user profiles and relationships
3. **Media Service:** Handle file uploads and storage
4. **Cache Layer:** Redis for feed caching and session management
5. **Database:** MySQL with read replicas

### **Database Schema**
```sql
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    content TEXT,
    media_urls JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE follows (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    follower_id BIGINT NOT NULL,
    following_id BIGINT NOT NULL,
    UNIQUE KEY unique_follow (follower_id, following_id)
);
```

### **Scalability Considerations**
- **Feed Generation:** Pre-compute feeds for active users
- **Media Storage:** CDN + S3 for file delivery
- **Database:** Read replicas for analytics queries

---

## 🔍 **Example 4: Search Engine**

### **Requirements**
- Web page crawling and indexing
- Search query processing
- Relevance ranking
- Autocomplete suggestions

### **Scale Estimation**
- 1B+ web pages indexed
- 100M+ queries per day
- Sub-second response time

### **High-Level Design**
```
Client → Load Balancer → Search Service → Query Processor
                                    ↓
                            ┌─────────────┐
                            │Index Service│
                            │Ranking     │
                            │Service     │
                            └─────────────┘
                                    ↓
                            Elasticsearch + Cache
```

### **Key Components**
1. **Web Crawler:** Fetch and parse web pages
2. **Index Service:** Build search indexes
3. **Query Processor:** Parse and optimize search queries
4. **Ranking Service:** Calculate relevance scores
5. **Search Index:** Elasticsearch for fast retrieval

### **Search Algorithm**
```python
def calculate_relevance_score(post, user_id):
    # Time decay factor
    hours_old = (datetime.utcnow() - post['created_at']).total_seconds() / 3600
    time_factor = 1 / (1 + hours_old / 24)
    
    # Engagement factor
    engagement_factor = (post['likes_count'] + post['comments_count'] * 2) / 100
    
    # Relationship factor
    relationship_factor = get_relationship_strength(post['user_id'], user_id)
    
    return time_factor * 0.4 + engagement_factor * 0.3 + relationship_factor * 0.3
```

---

## 💡 **Interview Tips**

### **1. Always Start with Requirements**
- Clarify functional and non-functional requirements
- Ask about scale and constraints
- Understand the problem before designing

### **2. Draw Clear Diagrams**
- Use boxes for services/components
- Show data flow with arrows
- Label important components

### **3. Discuss Trade-offs**
- Performance vs. consistency
- Availability vs. consistency
- Cost vs. performance

### **4. Consider Scalability**
- How will the system handle growth?
- What are the bottlenecks?
- How to distribute load?

### **5. Think About Failures**
- What happens if a service fails?
- How to handle partial failures?
- Recovery mechanisms

### **6. Practice Communication**
- Explain your thought process
- Ask clarifying questions
- Discuss alternatives

---

## 🎯 **Common Interview Questions**

1. **Design a URL Shortener**
2. **Design a Chat System**
3. **Design a Social Media Platform**
4. **Design a Search Engine**
5. **Design a Video Streaming Service**
6. **Design an E-commerce Platform**
7. **Design a Ride-Sharing Service**
8. **Design a Payment System**

---

## 🚀 **Next Steps**

1. **Practice Common Questions:** Start with the examples above
2. **Study Real Systems:** Learn from existing architectures
3. **Build Projects:** Implement your own systems
4. **Mock Interviews:** Practice with peers or mentors
5. **Stay Updated:** Follow industry best practices

**Remember: System design interviews test your ability to think through complex problems, not your knowledge of every technology. Focus on the process, communication, and logical thinking! 🎯**
