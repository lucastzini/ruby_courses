# Rails Learning Project - Main Guide

## Welcome to the Ruby on Rails Learning Journey!

This comprehensive project guides you from Rails beginner to advanced developer through structured exercises, hands-on projects, and real-world examples.

## 📚 Learning Path Overview

### Phase 1: Foundations (Weeks 1-2)
**Goal:** Understand Rails basics and MVC pattern

#### Exercises
- [Ruby Syntax Fundamentals](exercises/ruby-syntax/README.md)
  - Variables and Data Types
  - Arrays and Hashes
  - Methods and Blocks

#### Practical Lessons
- [01-fundamentals/hello-rails](01-fundamentals/hello-rails/README.md) - Your first Rails app
- [01-fundamentals/mvc-basics](01-fundamentals/mvc-basics/README.md) - Understanding the MVC pattern
- [01-fundamentals/routes-and-controllers](01-fundamentals/routes-and-controllers/README.md) - Routing and request handling
- [01-fundamentals/views-and-templates](01-fundamentals/views-and-templates/README.md) - ERB templates and helpers

**Key Concepts:**
- Rails project structure
- Controllers and actions
- Views and templates
- Basic routing
- ERB syntax

### Phase 2: Data & Persistence (Weeks 3-4)
**Goal:** Master databases, models, and relationships

#### Lessons
- [02-database-models/associations](02-database-models/associations/README.md) - Model relationships
- [02-database-models/validations](02-database-models/validations/README.md) - Data validation
- [02-database-models/migrations](02-database-models/migrations/README.md) - Database schema management
- [02-database-models/scopes-and-queries](02-database-models/scopes-and-queries/README.md) - Advanced queries
- [02-database-models/callbacks-and-hooks](02-database-models/callbacks-and-hooks/README.md) - Model lifecycle

**Key Concepts:**
- ActiveRecord models
- One-to-many relationships
- Many-to-many associations
- Model validations
- Database migrations
- Query optimization

### Phase 3: User Interaction (Weeks 5-6)
**Goal:** Handle forms, input, and user authentication

#### Lessons
- [03-forms-validation/form-helpers](03-forms-validation/form-helpers/README.md) - Form creation and handling
- [03-forms-validation/strong-parameters](03-forms-validation/strong-parameters/README.md) - Secure parameter filtering
- [03-forms-validation/custom-validations](03-forms-validation/custom-validations/README.md) - Custom validators
- [04-authentication-authorization/devise-setup](04-authentication-authorization/devise-setup/README.md) - User authentication
- [04-authentication-authorization/authorization](04-authentication-authorization/authorization/README.md) - Access control

**Key Concepts:**
- Form helpers
- Strong parameters
- Comprehensive validations
- User authentication
- Authorization/roles
- Session management

### Phase 4: Advanced Models (Weeks 7-8)
**Goal:** Complex associations and advanced patterns

#### Lessons
- [05-advanced-models/polymorphic-associations](05-advanced-models/polymorphic-associations/README.md)
- [05-advanced-models/nested-routes](05-advanced-models/nested-routes/README.md)
- [05-advanced-models/single-table-inheritance](05-advanced-models/single-table-inheritance/README.md)
- [05-advanced-models/counter-cache](05-advanced-models/counter-cache/README.md)

**Key Concepts:**
- Polymorphic associations
- Nested resources
- STI pattern
- Performance optimization
- Advanced scoping

### Phase 5: APIs (Weeks 9-10)
**Goal:** Build JSON APIs and RESTful services

#### Lessons
- [06-api-development/json-api](06-api-development/json-api/README.md)
- [06-api-development/rest-principles](06-api-development/rest-principles/README.md)
- [06-api-development/api-versioning](06-api-development/api-versioning/README.md)
- [06-api-development/serializers](06-api-development/serializers/README.md)

**Key Concepts:**
- RESTful API design
- JSON responses
- API authentication
- Serializers
- Versioning strategies

### Phase 6: Testing (Weeks 11-12)
**Goal:** Write comprehensive tests and maintain code quality

#### Lessons
- [07-testing/rspec-basics](07-testing/rspec-basics/README.md)
- [07-testing/model-specs](07-testing/model-specs/README.md)
- [07-testing/controller-specs](07-testing/controller-specs/README.md)
- [07-testing/integration-tests](07-testing/integration-tests/README.md)
- [07-testing/test-coverage](07-testing/test-coverage/README.md)

**Key Concepts:**
- RSpec framework
- Unit testing
- Integration testing
- Mocking and stubbing
- Test coverage

### Phase 7: Performance (Weeks 13-14)
**Goal:** Optimize applications for production

#### Lessons
- [08-performance/n-plus-one-queries](08-performance/n-plus-one-queries/README.md)
- [08-performance/caching-strategies](08-performance/caching-strategies/README.md)
- [08-performance/background-jobs](08-performance/background-jobs/README.md)
- [08-performance/database-optimization](08-performance/database-optimization/README.md)

**Key Concepts:**
- Query optimization
- Caching strategies
- Background jobs (Sidekiq)
- Database indexing
- Monitoring

### Phase 8: Frontend Integration (Weeks 15-16)
**Goal:** Modern frontend development with Rails

#### Lessons
- [09-front-end-integration/webpack-setup](09-front-end-integration/webpack-setup/README.md)
- [09-front-end-integration/bootstrap-integration](09-front-end-integration/bootstrap-integration/README.md)
- [09-front-end-integration/javascript-integration](09-front-end-integration/javascript-integration/README.md)
- [09-front-end-integration/stimulus-js](09-front-end-integration/stimulus-js/README.md)

**Key Concepts:**
- Asset pipeline
- CSS frameworks
- JavaScript integration
- Stimulus.js for interactivity
- Webpack configuration

### Phase 9: Deployment (Weeks 17-18)
**Goal:** Deploy production-ready applications

#### Lessons
- [10-deployment/environment-setup](10-deployment/environment-setup/README.md)
- [10-deployment/docker-containerization](10-deployment/docker-containerization/README.md)
- [10-deployment/ci-cd-pipeline](10-deployment/ci-cd-pipeline/README.md)
- [10-deployment/monitoring-logging](10-deployment/monitoring-logging/README.md)

**Key Concepts:**
- Environment configuration
- Docker containerization
- CI/CD pipelines
- Application monitoring
- Logging and debugging

## 🚀 Capstone Projects

Apply everything you've learned in real-world projects:

### [Blog Application](projects/blog-app/README.md)
**Focus:** Full CRUD, associations, user management
- Posts with categories and tags
- Comments and nested replies
- User profiles
- Search functionality

### [E-Commerce Platform](projects/ecommerce-app/README.md)
**Focus:** Complex associations, payments, orders
- Product catalog
- Shopping cart
- Order management
- Payment processing
- Inventory management

### [Social Network](projects/social-network/README.md)
**Focus:** User relationships, feeds, real-time updates
- User profiles and followers
- Activity feed
- Messaging
- Notifications
- Real-time updates with WebSockets

### [Task Management System](projects/task-manager/README.md)
**Focus:** Collaboration, permissions, automation
- Teams and projects
- Task assignment and tracking
- Comments and mentions
- Notifications
- Reports and analytics

## 📖 Reference Materials

### [Cheatsheet](notes/cheatsheet.md)
Quick reference for common Rails patterns and commands.

### [Best Practices](notes/best-practices.md)
Rails conventions, code organization, and development standards.

### [Gems Guide](notes/gems-guide.md)
Overview of popular Rails gems and their uses.

### [Troubleshooting](notes/troubleshooting.md)
Common issues and solutions.

## 💪 Exercises by Category

### Code Challenges
- Daily programming challenges using Rails concepts
- Increasingly complex problems
- Peer-reviewed solutions

### Refactoring
- Real code examples that need improvement
- Practice recognizing and fixing code smells
- Learn best practices

## 🎯 Getting Started

### Prerequisites
- Ruby 3.0+ installed
- Rails 7.0+ installed
- SQLite3 or PostgreSQL
- Text editor (VS Code recommended)

### Environment Setup

```bash
# Check Ruby and Rails versions
ruby --version
rails --version

# Clone this repository
cd /home/ltauberz/dev/ror

# Start with Phase 1
cd 01-fundamentals/hello-rails
rails new my_first_app
cd my_first_app
rails server
```

## 📋 How to Use This Project

1. **Read the Material:** Start with each phase's README files
2. **Follow Along:** Code along with examples
3. **Complete Exercises:** Solve provided exercises
4. **Check Solutions:** Compare with solution examples
5. **Build Projects:** Create capstone projects
6. **Review:** Study reference materials and best practices

## 🔍 Daily Study Routine

### Beginner (Weeks 1-6)
- Morning: 1-2 hours reading and coding along
- Afternoon: 2-3 hours solving exercises
- Evening: 1 hour reviewing solutions

### Intermediate (Weeks 7-12)
- Morning: 1 hour studying advanced concepts
- Afternoon: 3-4 hours building features
- Evening: 1 hour testing and documentation

### Advanced (Weeks 13-18)
- Morning: 1 hour architectural planning
- Afternoon: 4-5 hours implementing projects
- Evening: 1-2 hours optimization and testing

## 🤝 Community Resources

### Recommended Learning Resources
- [Rails Official Documentation](https://guides.rubyonrails.org)
- [Ruby Official Docs](https://www.ruby-lang.org/en/documentation/)
- [Rails API Documentation](https://api.rubyonrails.org)

### Practice Platforms
- [Codewars](https://www.codewars.com) - Ruby and Rails challenges
- [HackerRank](https://www.hackerrank.com) - Programming challenges
- [LeetCode](https://www.leetcode.com) - Algorithm practice

## ✨ Success Tips

1. **Code Daily:** Consistency beats intensity
2. **Build Projects:** Theory + practice = mastery
3. **Read Others' Code:** Study Rails source and popular gems
4. **Write Tests:** Test-driven development improves quality
5. **Contribute:** Open source contribution accelerates learning
6. **Join Community:** Ruby/Rails communities are welcoming
7. **Ask Questions:** Don't get stuck; seek help
8. **Document:** Write notes and create your own cheatsheet

## 📊 Progress Tracking

Keep track of completed phases:

- [ ] Phase 1: Foundations
- [ ] Phase 2: Data & Persistence
- [ ] Phase 3: User Interaction
- [ ] Phase 4: Advanced Models
- [ ] Phase 5: APIs
- [ ] Phase 6: Testing
- [ ] Phase 7: Performance
- [ ] Phase 8: Frontend Integration
- [ ] Phase 9: Deployment

## 🎓 Certification

After completing all 9 phases and capstone projects, you'll have:
- ✅ Deep understanding of Rails architecture
- ✅ Experience building real-world applications
- ✅ Knowledge of testing and best practices
- ✅ Portfolio projects to showcase
- ✅ Job-ready Rails skills

## 📞 Support

For questions, issues, or improvements:
1. Review the troubleshooting guide
2. Check the relevant README files
3. Search Rails documentation
4. Ask in Ruby/Rails communities

---

**Happy Learning! 🚀**

Start with [Phase 1: Foundations](01-fundamentals/hello-rails/README.md) and progress through each phase at your own pace.

