# Scopes and Advanced Queries

## Objective
Master Active Record scopes and advanced querying techniques to write clean, reusable database queries.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 02-database-models/migrations

## Key Concepts
- Defining scopes with `scope` and lambda
- Chaining scopes for complex queries
- Writing class methods vs scopes
- Query optimization with includes and joins
- Parameterized scopes for dynamic queries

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
You'll learn to encapsulate query logic in reusable scopes that make your code more readable and maintainable. Scopes enable you to compose complex queries declaratively while keeping your controllers and views simple.

## Learning Resources
- [Rails Scopes Guide](https://guides.rubyonrails.org/active_record_querying.html#scopes)
- [Active Record Query Interface](https://guides.rubyonrails.org/active_record_querying.html)
