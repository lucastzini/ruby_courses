# Single Table Inheritance

## Objective
Use Single Table Inheritance (STI) to share schema across different model types efficiently.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 02-database-models/migrations

## Key Concepts
- STI model hierarchy and setup
- Type column and model selection
- Shared and specialized behavior
- STI scoping and queries
- When to use STI vs polymorphism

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
You'll learn to use a single table with a type column to represent different model subclasses, enabling polymorphic behavior while sharing schema and common code.

## Learning Resources
- [Single Table Inheritance](https://guides.rubyonrails.org/association_basics.html#single-table-inheritance)
