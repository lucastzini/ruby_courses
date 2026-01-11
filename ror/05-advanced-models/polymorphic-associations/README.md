# Polymorphic Associations

## Objective
Create flexible associations that allow a model to belong to multiple model types.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 02-database-models/migrations

## Key Concepts
- Polymorphic belongs_to and has_many relationships
- Type and ID columns for polymorphism
- Querying polymorphic associations
- Use cases: comments, likes, attachments
- Limitations and best practices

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
You'll learn to design flexible associations for cross-cutting features like comments that can be attached to multiple resource types, or notifications that can reference different entities.

## Learning Resources
- [Polymorphic Associations](https://guides.rubyonrails.org/association_basics.html#polymorphic-associations)
