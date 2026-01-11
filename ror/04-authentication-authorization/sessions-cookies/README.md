# Sessions and Cookies

## Objective
Understand how Rails manages user sessions through cookies for persistent authentication.

## Prerequisites
- 01-fundamentals/hello-rails
- 01-fundamentals/routes-and-controllers
- 03-forms-validation/strong-parameters

## Key Concepts
- Session storage and lifecycle
- Secure cookie handling
- Flash messages for user feedback
- Session expiration and timeout
- CSRF protection with Rails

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
You'll understand the mechanisms Rails uses to maintain user authentication across requests through encrypted cookies. Learn how to store and retrieve session data securely while protecting against common attacks.

## Learning Resources
- [Rails Session Guide](https://guides.rubyonrails.org/action_controller_overview.html#session)
- [Security Guide - Cookies](https://guides.rubyonrails.org/security.html#cookies)
