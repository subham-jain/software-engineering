# Node.js Express API Template

A production-ready Node.js API template with Express.js, TypeScript, and best practices.

## Features

- 🚀 **Express.js** - Fast, unopinionated web framework
- 🔷 **TypeScript** - Type-safe development
- 🗄️ **PostgreSQL** - Robust relational database
- 🔐 **JWT Authentication** - Secure user authentication
- ✅ **Jest Testing** - Comprehensive testing framework
- 📝 **Swagger/OpenAPI** - API documentation
- 🔒 **Security Middleware** - Helmet, CORS, rate limiting
- 📊 **Logging** - Winston structured logging
- 🐳 **Docker** - Containerized development and deployment

## Quick Start

```bash
# Clone this template
git clone <repository-url>
cd node-express-template

# Install dependencies
npm install

# Set up environment variables
cp .env.example .env

# Run database migrations
npm run migrate

# Start development server
npm run dev

# Run tests
npm test

# Build for production
npm run build
```

## Project Structure

```
src/
├── config/              # Configuration files
├── controllers/         # Route controllers
├── middleware/          # Custom middleware
├── models/              # Database models
├── routes/              # API routes
├── services/            # Business logic
├── types/               # TypeScript type definitions
├── utils/               # Utility functions
└── app.ts              # Application entry point
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login
- `POST /api/auth/logout` - User logout
- `POST /api/auth/refresh` - Refresh token
- `GET /api/auth/me` - Get current user

### Users
- `GET /api/users` - Get all users (admin only)
- `GET /api/users/:id` - Get user by ID
- `PUT /api/users/:id` - Update user
- `DELETE /api/users/:id` - Delete user (admin only)

### Health Check
- `GET /api/health` - API health status

## Environment Variables

Create a `.env` file:
```env
# Server Configuration
NODE_ENV=development
PORT=3000
HOST=localhost

# Database
DATABASE_URL=postgresql://username:password@localhost:5432/database_name
DATABASE_TEST_URL=postgresql://username:password@localhost:5432/database_test

# JWT
JWT_SECRET=your-super-secret-jwt-key
JWT_EXPIRES_IN=24h
JWT_REFRESH_EXPIRES_IN=7d

# Security
BCRYPT_ROUNDS=12
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100

# Logging
LOG_LEVEL=info
```

## Database Setup

### PostgreSQL Installation
```bash
# macOS (using Homebrew)
brew install postgresql
brew services start postgresql

# Ubuntu/Debian
sudo apt update
sudo apt install postgresql postgresql-contrib
sudo systemctl start postgresql
```

### Database Creation
```sql
CREATE DATABASE your_database_name;
CREATE DATABASE your_database_test;
```

### Running Migrations
```bash
# Run all migrations
npm run migrate

# Rollback last migration
npm run migrate:rollback

# Create new migration
npm run migrate:create -- --name migration_name
```

## Development Guidelines

### Controller Structure
```typescript
import { Request, Response, NextFunction } from 'express';
import { UserService } from '../services/UserService';

export class UserController {
  private userService: UserService;

  constructor() {
    this.userService = new UserService();
  }

  public getUsers = async (
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> => {
    try {
      const users = await this.userService.getAllUsers();
      res.json({ success: true, data: users });
    } catch (error) {
      next(error);
    }
  };
}
```

### Service Layer
```typescript
import { User } from '../models/User';
import { DatabaseError } from '../utils/errors';

export class UserService {
  public async getAllUsers(): Promise<User[]> {
    try {
      const users = await User.findAll();
      return users;
    } catch (error) {
      throw new DatabaseError('Failed to fetch users', error);
    }
  }
}
```

### Middleware
```typescript
import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { UnauthorizedError } from '../utils/errors';

export const authenticateToken = (
  req: Request,
  res: Response,
  next: NextFunction
): void => {
  const authHeader = req.headers.authorization;
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    throw new UnauthorizedError('Access token required');
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET!);
    req.user = decoded;
    next();
  } catch (error) {
    throw new UnauthorizedError('Invalid token');
  }
};
```

### Error Handling
```typescript
import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';

export const errorHandler = (
  error: Error,
  req: Request,
  res: Response,
  next: NextFunction
): void => {
  logger.error('Error occurred:', {
    error: error.message,
    stack: error.stack,
    url: req.url,
    method: req.method,
    ip: req.ip,
  });

  if (error.name === 'ValidationError') {
    res.status(400).json({
      success: false,
      error: 'Validation Error',
      details: error.message,
    });
  } else if (error.name === 'UnauthorizedError') {
    res.status(401).json({
      success: false,
      error: 'Unauthorized',
      message: error.message,
    });
  } else {
    res.status(500).json({
      success: false,
      error: 'Internal Server Error',
      message: 'Something went wrong',
    });
  }
};
```

## Testing

### Running Tests
```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:coverage

# Run tests in watch mode
npm run test:watch

# Run specific test file
npm test -- user.test.ts
```

### Test Structure
```typescript
import request from 'supertest';
import { app } from '../app';
import { User } from '../models/User';

describe('User API', () => {
  beforeEach(async () => {
    await User.destroy({ where: {} });
  });

  describe('POST /api/users', () => {
    it('should create a new user', async () => {
      const userData = {
        email: 'test@example.com',
        password: 'password123',
        name: 'Test User',
      };

      const response = await request(app)
        .post('/api/users')
        .send(userData)
        .expect(201);

      expect(response.body.success).toBe(true);
      expect(response.body.data.email).toBe(userData.email);
    });
  });
});
```

## Security Features

- **Helmet**: Security headers
- **CORS**: Cross-origin resource sharing
- **Rate Limiting**: Prevent abuse
- **Input Validation**: Joi schema validation
- **SQL Injection Protection**: Parameterized queries
- **XSS Protection**: Input sanitization
- **CSRF Protection**: CSRF tokens

## Performance Optimization

- **Compression**: Gzip compression
- **Caching**: Redis caching layer
- **Database Indexing**: Optimized queries
- **Connection Pooling**: Database connection management
- **Async Operations**: Non-blocking I/O

## Deployment

### Docker
```bash
# Build image
docker build -t your-app .

# Run container
docker run -p 3000:3000 your-app

# Using docker-compose
docker-compose up -d
```

### Environment-Specific Configs
```typescript
// config/database.ts
export const databaseConfig = {
  development: {
    url: process.env.DATABASE_URL,
    logging: true,
  },
  production: {
    url: process.env.DATABASE_URL,
    logging: false,
    ssl: true,
  },
  test: {
    url: process.env.DATABASE_TEST_URL,
    logging: false,
  },
};
```

## Monitoring & Logging

### Health Checks
```typescript
app.get('/api/health', async (req, res) => {
  try {
    // Check database connection
    await sequelize.authenticate();
    
    res.json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
      uptime: process.uptime(),
      environment: process.env.NODE_ENV,
    });
  } catch (error) {
    res.status(503).json({
      status: 'unhealthy',
      error: error.message,
    });
  }
});
```

### Structured Logging
```typescript
import winston from 'winston';

export const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),
  transports: [
    new winston.transports.Console(),
    new winston.transports.File({ filename: 'error.log', level: 'error' }),
    new winston.transports.File({ filename: 'combined.log' }),
  ],
});
```

## Contributing

1. Follow the existing code structure
2. Write tests for new features
3. Ensure security best practices
4. Update API documentation
5. Follow the commit message convention

## License

MIT License - see LICENSE file for details
