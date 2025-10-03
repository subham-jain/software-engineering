# Code Review Quick Reference

## 🚨 Critical Issues (Always Block)

### Security Vulnerabilities
- **SQL Injection**: Raw SQL queries with user input
- **XSS**: Unescaped user input in HTML
- **Authentication Bypass**: Missing auth checks
- **Sensitive Data Exposure**: Logs, errors, or responses containing secrets
- **CSRF**: Missing CSRF tokens on state-changing operations

### Performance Issues
- **N+1 Queries**: Multiple database calls in loops
- **Memory Leaks**: Unclosed resources, event listeners
- **Blocking Operations**: Synchronous operations in async contexts
- **Inefficient Algorithms**: O(n²) or worse complexity without justification

### Data Integrity
- **Missing Validation**: No input sanitization or validation
- **Race Conditions**: Concurrent access without proper locking
- **Transaction Issues**: Incomplete database transactions
- **Data Loss Risk**: Destructive operations without confirmation

## ⚠️ Important Issues (Usually Block)

### Code Quality
- **Large Functions**: Functions > 20-30 lines
- **Deep Nesting**: More than 4-5 levels of nesting
- **Code Duplication**: Repeated logic that could be extracted
- **Poor Error Handling**: Generic error messages or missing error handling

### Testing
- **No Tests**: New features without tests
- **Low Coverage**: < 80% test coverage for critical code
- **Missing Edge Cases**: Tests don't cover error conditions
- **Test Quality**: Tests that don't actually verify behavior

### Architecture
- **Tight Coupling**: Components that are hard to test or modify
- **Missing Abstractions**: Business logic mixed with presentation/IO
- **Poor Separation**: Concerns not properly separated

## 💡 Minor Issues (Suggest, Don't Block)

### Code Style
- **Naming**: Variables/functions could be more descriptive
- **Formatting**: Inconsistent indentation, spacing
- **Comments**: Missing or outdated comments
- **Imports**: Unused imports or poor import organization

### Documentation
- **README Updates**: Missing documentation updates
- **API Docs**: Incomplete or unclear API documentation
- **Code Comments**: Complex logic could use more explanation

### Future Improvements
- **Performance**: Could be optimized but not critical
- **Maintainability**: Code could be refactored for clarity
- **Features**: Additional functionality that could be added

## ✅ Approval Criteria

### Must Have
- [ ] All critical issues resolved
- [ ] Security considerations addressed
- [ ] Adequate test coverage (80%+)
- [ ] No breaking changes (or properly documented)
- [ ] Documentation updated

### Should Have
- [ ] Code follows project standards
- [ ] Performance implications considered
- [ ] Error handling implemented
- [ ] Logging and monitoring added

### Nice to Have
- [ ] Code is well-documented
- [ ] Performance optimizations included
- [ ] Accessibility considerations
- [ ] Future-proof design

## 🔍 Review Focus by Change Type

### New Feature
- **Functionality**: Does it work as intended?
- **Testing**: Comprehensive test coverage
- **Documentation**: User guides, API docs
- **Security**: Input validation, auth checks
- **Performance**: Scalability considerations

### Bug Fix
- **Root Cause**: Is the real issue fixed?
- **Regression**: Does it break existing functionality?
- **Testing**: Edge cases covered?
- **Similar Issues**: Are there other similar bugs?

### Refactoring
- **Behavior**: No functional changes
- **Tests**: All tests still pass
- **Performance**: No performance regression
- **Readability**: Code is actually clearer

### Performance Improvement
- **Measurement**: Is improvement measurable?
- **Trade-offs**: What are the costs?
- **Testing**: Performance tests included?
- **Monitoring**: Metrics added?

## 📝 Review Comments

### Positive Feedback
```
✅ Great work! This implementation is clean and well-tested.
🎯 Excellent separation of concerns in this refactoring.
🔒 Good security practices with input validation.
📚 Clear documentation and examples.
```

### Constructive Feedback
```
💡 Consider extracting this logic into a separate function for reusability.
🔍 This edge case might need additional error handling.
📊 Could you add some performance metrics to monitor this change?
🧪 This test case could be more comprehensive.
```

### Blocking Issues
```
❌ This security vulnerability needs to be fixed before approval.
🚨 The performance regression is too significant to merge.
⚠️ Missing tests for critical error paths.
```

## 🚀 Review Workflow

### 1. Initial Scan (2-3 minutes)
- Read MR description and title
- Check for obvious issues
- Understand the scope of changes

### 2. Code Review (10-20 minutes)
- Review code structure and logic
- Check for security issues
- Verify error handling
- Assess test coverage

### 3. Testing Verification (5-10 minutes)
- Run tests locally if needed
- Check test coverage
- Verify edge cases

### 4. Documentation Review (2-3 minutes)
- Check README updates
- Verify API documentation
- Review code comments

### 5. Decision & Feedback
- Approve, request changes, or provide feedback
- Use appropriate templates
- Be specific about issues and suggestions

## 🎯 Common Review Patterns

### Frontend Changes
- **Component Design**: Reusable, accessible, responsive
- **State Management**: Proper state handling, no prop drilling
- **Performance**: Bundle size, rendering optimization
- **Testing**: Component testing, user interaction testing

### Backend Changes
- **API Design**: RESTful, consistent, well-documented
- **Database**: Efficient queries, proper indexing, transactions
- **Security**: Input validation, authentication, authorization
- **Error Handling**: Proper HTTP status codes, meaningful messages

### Infrastructure Changes
- **Configuration**: Environment-specific configs, secrets management
- **Deployment**: Rollback procedures, health checks
- **Monitoring**: Logging, metrics, alerting
- **Security**: Network policies, access controls

## 📊 Review Metrics

### Track These Metrics
- **Review Time**: Average time per review
- **Approval Rate**: Percentage of MRs approved on first review
- **Issue Detection**: Number of issues found per review
- **Developer Satisfaction**: Feedback on review quality

### Goals
- **Review Time**: < 30 minutes for most MRs
- **Approval Rate**: > 70% on first review
- **Issue Detection**: Catch critical issues early
- **Developer Satisfaction**: Positive feedback from team

## 🆘 When to Escalate

### Escalate to Senior Developer/Architect
- **Security Concerns**: Potential vulnerabilities
- **Architecture Changes**: Major design decisions
- **Performance Issues**: Significant performance impact
- **Breaking Changes**: Changes affecting multiple teams

### Escalate to Security Team
- **Authentication Changes**: Login, authorization logic
- **Data Handling**: Sensitive data processing
- **External Integrations**: Third-party API integrations
- **File Uploads**: File processing and storage

### Escalate to DevOps/Infrastructure
- **Deployment Changes**: CI/CD pipeline modifications
- **Environment Changes**: Configuration updates
- **Database Changes**: Schema modifications, migrations
- **Monitoring Changes**: Logging, metrics, alerting

## 💭 Review Philosophy

### Remember
- **Goal**: Improve code quality and help developers grow
- **Approach**: Collaborative, not confrontational
- **Focus**: Code, not the developer
- **Timing**: Respond within 24 hours
- **Learning**: Use reviews as teaching opportunities

### Best Practices
- **Be Specific**: Point to exact lines and explain why
- **Be Constructive**: Suggest solutions, not just problems
- **Be Respectful**: Treat developers with respect
- **Be Educational**: Explain the reasoning behind suggestions
- **Be Timely**: Don't let reviews sit for days
