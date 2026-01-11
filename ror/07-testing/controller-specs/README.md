# Controller Specifications

## Objective
Test controller logic, routing, and responses effectively.

## Prerequisites
- 01-fundamentals/hello-rails
- 01-fundamentals/routes-and-controllers
- 07-testing/rspec-basics
- 07-testing/model-specs

## Key Concepts
- Testing request/response cycles
- Mocking model behavior in controllers
- Testing authorization and authentication
- Parameter handling and validation
- Response status and content verification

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
You'll learn to test controller behavior at the right abstraction level, verifying that controllers properly delegate to models, enforce access control, and render appropriate responses.

## Learning Resources
- [RSpec for Rails Controllers](https://relishapp.com/rspec/rspec-rails/docs/controller-specs)
