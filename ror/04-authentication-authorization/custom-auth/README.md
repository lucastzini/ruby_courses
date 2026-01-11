# Custom Authentication

## Objective
Build custom authentication from scratch without gems, understanding core concepts.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 03-forms-validation/strong-parameters
- 04-authentication-authorization/sessions-cookies

## Key Concepts
- Password hashing with bcrypt
- User login/logout flow
- Authentication helpers and filters
- Current user context management
- Securing password fields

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
You'll implement a complete custom authentication system, learning how password security works, how to maintain user context across requests, and the fundamentals that gems like Devise are built upon.

## Learning Resources
- [Rails Security Guide](https://guides.rubyonrails.org/security.html)
- [bcrypt Ruby Gem](https://github.com/bcrypt-ruby/bcrypt-ruby)
