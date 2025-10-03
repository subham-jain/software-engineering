# Merge Request Templates

This document provides templates and examples for creating effective merge requests.

## MR Description Template

### Basic Template
```markdown
## 🎯 Overview
Brief description of what this MR accomplishes.

## 🔗 Related Issues
- Closes #[issue-number]
- Related to #[issue-number]

## 📝 Changes Made
- [ ] Feature A implemented
- [ ] Bug B fixed
- [ ] Component C refactored

## 🧪 Testing
- [ ] Unit tests added/updated
- [ ] Integration tests pass
- [ ] Manual testing completed
- [ ] Edge cases tested

## 📚 Documentation
- [ ] README updated
- [ ] API documentation updated
- [ ] Code comments added

## 🚨 Breaking Changes
- None
- OR: List breaking changes here

## 📸 Screenshots
[Add screenshots for UI changes]

## 🔍 Review Focus Areas
- Security implications
- Performance impact
- Error handling
- [Other specific areas]

## 📋 Checklist
- [ ] Self-review completed
- [ ] Code follows project standards
- [ ] Tests are comprehensive
- [ ] Documentation is updated
- [ ] No debugging code left
```

## Feature Implementation MR

```markdown
## 🎯 Overview
Implements user authentication system with JWT tokens and role-based access control.

## 🔗 Related Issues
- Closes #123 - User authentication required
- Related to #124 - Role management system

## 📝 Changes Made
- [ ] JWT token generation and validation
- [ ] User login/logout endpoints
- [ ] Password hashing with bcrypt
- [ ] Role-based middleware
- [ ] User registration with email verification
- [ ] Password reset functionality

## 🧪 Testing
- [ ] Unit tests for auth service (95% coverage)
- [ ] Integration tests for auth endpoints
- [ ] Manual testing with Postman
- [ ] Security testing for common vulnerabilities

## 📚 Documentation
- [ ] API documentation updated with auth endpoints
- [ ] README updated with setup instructions
- [ ] Code comments for complex logic

## 🚨 Breaking Changes
- New environment variables required: `JWT_SECRET`, `JWT_EXPIRES_IN`
- Database migration required for users table

## 📸 Screenshots
N/A - Backend changes only

## 🔍 Review Focus Areas
- Security: JWT implementation, password hashing
- Performance: Token validation efficiency
- Error handling: Invalid credentials, expired tokens
- Database: User table design and indexes

## 📋 Checklist
- [x] Self-review completed
- [x] Code follows project standards
- [x] Tests are comprehensive
- [x] Documentation is updated
- [x] No debugging code left
```

## Bug Fix MR

```markdown
## 🎯 Overview
Fixes memory leak in image processing service causing high memory usage over time.

## 🔗 Related Issues
- Closes #456 - Memory leak in image service
- Related to #457 - Performance monitoring

## 📝 Changes Made
- [ ] Fixed resource cleanup in image processor
- [ ] Added proper error handling for failed operations
- [ ] Implemented connection pooling for database
- [ ] Added memory usage monitoring

## 🧪 Testing
- [ ] Unit tests for resource cleanup
- [ ] Load testing to verify memory stability
- [ ] Manual testing with large image batches
- [ ] Performance testing to ensure no regression

## 📚 Documentation
- [ ] Updated troubleshooting guide
- [ ] Added performance notes

## 🚨 Breaking Changes
- None

## 📸 Screenshots
N/A - Backend fix

## 🔍 Review Focus Areas
- Performance: Memory usage patterns
- Error handling: Resource cleanup
- Testing: Load testing methodology

## 📋 Checklist
- [x] Self-review completed
- [x] Code follows project standards
- [x] Tests are comprehensive
- [x] Documentation is updated
- [x] No debugging code left
```

## Refactoring MR

```markdown
## 🎯 Overview
Refactors user service to improve maintainability and reduce code duplication.

## 🔗 Related Issues
- Closes #789 - Refactor user service
- Related to #790 - Code quality improvement

## 📝 Changes Made
- [ ] Extracted common validation logic to shared utilities
- [ ] Split large service methods into smaller, focused functions
- [ ] Improved error handling consistency
- [ ] Added interface abstractions for better testing
- [ ] Updated logging to use structured logging

## 🧪 Testing
- [ ] All existing tests pass
- [ ] New unit tests for extracted utilities
- [ ] Integration tests verify no regression
- [ ] Performance testing shows no degradation

## 📚 Documentation
- [ ] Updated service documentation
- [ ] Added code examples for new utilities

## 🚨 Breaking Changes
- None - Public API unchanged

## 📸 Screenshots
N/A - Backend refactoring

## 🔍 Review Focus Areas
- Code quality: Function size, naming, structure
- Maintainability: Separation of concerns
- Testing: Coverage and test quality
- Performance: No regression verification

## 📋 Checklist
- [x] Self-review completed
- [x] Code follows project standards
- [x] Tests are comprehensive
- [x] Documentation is updated
- [x] No debugging code left
```

## Frontend Component MR

```markdown
## 🎯 Overview
Adds new data table component with sorting, filtering, and pagination capabilities.

## 🔗 Related Issues
- Closes #234 - Data table component needed
- Related to #235 - User management interface

## 📝 Changes Made
- [ ] New DataTable component with TypeScript
- [ ] Sorting functionality for all columns
- [ ] Filtering with search input
- [ ] Pagination with configurable page sizes
- [ ] Responsive design for mobile devices
- [ ] Accessibility features (ARIA labels, keyboard navigation)

## 🧪 Testing
- [ ] Unit tests for component logic (90% coverage)
- [ ] Component testing with React Testing Library
- [ ] Accessibility testing with axe-core
- [ ] Cross-browser testing (Chrome, Firefox, Safari)

## 📚 Documentation
- [ ] Component storybook stories
- [ ] Usage examples and props documentation
- [ ] Accessibility guidelines

## 🚨 Breaking Changes
- None - New component

## 📸 Screenshots
![Data Table Desktop](screenshots/data-table-desktop.png)
![Data Table Mobile](screenshots/data-table-mobile.png)

## 🔍 Review Focus Areas
- UI/UX: Component design and usability
- Accessibility: ARIA implementation, keyboard navigation
- Performance: Large dataset handling
- Responsiveness: Mobile and tablet layouts

## 📋 Checklist
- [x] Self-review completed
- [x] Code follows project standards
- [x] Tests are comprehensive
- [x] Documentation is updated
- [x] No debugging code left
```

## Database Migration MR

```markdown
## 🎯 Overview
Adds new user preferences table and migrates existing user data.

## 🔗 Related Issues
- Closes #567 - User preferences feature
- Related to #568 - User profile enhancement

## 📝 Changes Made
- [ ] New user_preferences table schema
- [ ] Migration script for existing users
- [ ] Rollback script for safety
- [ ] Updated user model to include preferences
- [ ] Added database indexes for performance

## 🧪 Testing
- [ ] Migration tested on staging database
- [ ] Rollback tested successfully
- [ ] Performance testing with large datasets
- [ ] Data integrity verification

## 📚 Documentation
- [ ] Migration guide updated
- [ ] Database schema documentation
- [ ] Rollback procedures documented

## 🚨 Breaking Changes
- Database migration required
- Application restart required after migration

## 📸 Screenshots
N/A - Database changes

## 🔍 Review Focus Areas
- Database design: Schema normalization, indexes
- Migration safety: Rollback procedures
- Performance: Query optimization
- Data integrity: Constraint validation

## 📋 Checklist
- [x] Self-review completed
- [x] Code follows project standards
- [x] Tests are comprehensive
- [x] Documentation is updated
- [x] No debugging code left
```

## Tips for Effective MR Descriptions

### Do's ✅
- **Be specific**: Describe exactly what changed and why
- **Include context**: Explain the problem being solved
- **Show testing**: Demonstrate that changes are well-tested
- **Highlight risks**: Point out potential issues for reviewers
- **Use checkboxes**: Make it easy to track progress
- **Add screenshots**: Visual aids for UI changes
- **Link issues**: Connect MR to project tracking

### Don'ts ❌
- **Vague descriptions**: "Fixed some bugs" or "Improved performance"
- **Missing context**: No explanation of why changes are needed
- **Incomplete testing**: No mention of testing approach
- **Hidden breaking changes**: Surprise changes that affect other developers
- **Poor formatting**: Hard to read or navigate
- **Missing links**: No connection to project issues

### Review Request Message
When requesting review, consider adding:
```markdown
@reviewer1 @reviewer2 

Please review this MR for:
- [ ] Code quality and structure
- [ ] Security implications  
- [ ] Performance impact
- [ ] Testing coverage
- [ ] Documentation completeness

**Priority**: High/Medium/Low
**Estimated review time**: 15-30 minutes
**Focus areas**: [Specific areas you want reviewed]
```
