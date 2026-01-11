# Authorization and Access Control

## Objective
Implement fine-grained access control to restrict what authenticated users can do.

## Prerequisites
- 01-fundamentals/hello-rails
- 04-authentication-authorization/custom-auth
- 04-authentication-authorization/sessions-cookies

## Key Concepts
- Role-based access control (RBAC)
- Permission checking in controllers and views
- Authorization helpers and policies
- Pundit and CanCanCan patterns
- Resource ownership and access

## How to Use These Exercises
Run the exercises file:
```bash
ruby exercises.rb
```

Run the test suite:
```bash
bundle exec rspec spec/exercises_spec.rb
```

## What You'll Learn
You'll go beyond authentication to implement authorization, controlling what each user can access and modify. Learn patterns for checking permissions throughout your application cleanly and consistently.

## Learning Resources
- [Pundit Authorization Gem](https://github.com/varvet/pundit)
- [CanCanCan Authorization](https://github.com/CanCanCommunity/cancancan)
