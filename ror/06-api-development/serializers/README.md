# API Serializers

## Objective
Transform model data into clean JSON responses with serializers for API development.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 06-api-development/rest-principles

## Key Concepts
- ActiveModel::Serializers and similar tools
- Custom attributes and computed fields
- Nested serialization for associations
- Conditional field inclusion
- Performance optimization in serializers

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
You'll learn to structure API responses cleanly using serializers, controlling which fields are included, formatting data appropriately, and avoiding common pitfalls like N+1 queries in API endpoints.

## Learning Resources
- [ActiveModel Serializers](https://github.com/rails-api/active_model_serializers)
- [JSON API Specification](https://jsonapi.org/)
