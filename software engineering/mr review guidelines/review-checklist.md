# Code Review Checklist

## Quick Review Checklist

### ✅ Pre-Review (Developer)
- [ ] Self-review completed
- [ ] All tests passing
- [ ] No debugging code left
- [ ] Proper error handling
- [ ] Security considerations addressed
- [ ] Performance implications considered

### 🔍 Code Quality
- [ ] Code is readable and understandable
- [ ] Naming conventions followed
- [ ] No code duplication (DRY principle)
- [ ] Functions/classes have single responsibility
- [ ] Proper error handling and validation
- [ ] Appropriate logging implemented

### 🏗️ Architecture & Design
- [ ] Separation of concerns maintained
- [ ] Dependencies are minimal and well-managed
- [ ] APIs and interfaces are well-designed
- [ ] Solution is scalable and maintainable
- [ ] No anti-patterns used

### 🔒 Security
- [ ] Input validation implemented
- [ ] Authentication mechanisms are secure
- [ ] Authorization checks in place
- [ ] Sensitive data is protected
- [ ] No SQL injection vulnerabilities
- [ ] XSS prevention implemented
- [ ] CSRF protection in place

### ⚡ Performance
- [ ] Algorithms and data structures are efficient
- [ ] Database queries are optimized
- [ ] Appropriate caching strategies
- [ ] Memory and CPU usage is reasonable
- [ ] Long-running operations are async

### 🧪 Testing
- [ ] Adequate unit test coverage (80%+)
- [ ] Integration tests for critical paths
- [ ] Edge cases are tested
- [ ] Tests are meaningful and maintainable
- [ ] Test data is appropriate

### 📚 Documentation
- [ ] Public APIs documented
- [ ] Complex logic explained
- [ ] Usage examples provided
- [ ] README files updated
- [ ] Breaking changes documented

## Review Decision

### ✅ Approve
- All critical issues resolved
- Code meets quality standards
- Tests are comprehensive
- Documentation is complete

### 🔄 Request Changes
- Critical issues need fixing
- Security vulnerabilities present
- Performance issues identified
- Insufficient test coverage

### 💡 General Feedback
- Minor improvements suggested
- Questions about implementation
- Future enhancement ideas
- No blocking issues

## Review Notes Template

```
## Summary
[Brief overview of the changes]

## What I Reviewed
- [ ] Code quality and structure
- [ ] Security considerations
- [ ] Performance implications
- [ ] Testing coverage
- [ ] Documentation

## Issues Found
### Critical
- [ ] Issue 1
- [ ] Issue 2

### Minor
- [ ] Suggestion 1
- [ ] Suggestion 2

## Questions
- Question 1?
- Question 2?

## Decision
- [ ] ✅ Approve
- [ ] ❌ Request Changes
- [ ] 💡 General Feedback

## Comments
[Additional feedback and suggestions]
```

## Quick Commands

### Git Commands for Reviewers
```bash
# Checkout the MR branch
git fetch origin
git checkout feature-branch-name

# Run tests
npm test
# or
python -m pytest
# or
mvn test

# Check for linting issues
npm run lint
# or
flake8 .
# or
mvn checkstyle:check

# Check code coverage
npm run test:coverage
# or
python -m pytest --cov
# or
mvn jacoco:report
```

### Common Review Patterns
- **Security**: Look for input validation, authentication, authorization
- **Performance**: Check for N+1 queries, inefficient algorithms, missing caching
- **Testing**: Verify test coverage, edge cases, error conditions
- **Documentation**: Ensure APIs are documented, examples provided
- **Code Quality**: Check readability, naming, structure, error handling
