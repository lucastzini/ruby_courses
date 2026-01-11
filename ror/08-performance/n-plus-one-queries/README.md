# N+1 Query Problem

## Objective
Identify and fix N+1 query problems that degrade database performance.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 02-database-models/scopes-and-queries

## Key Concepts
- Understanding N+1 query patterns
- Using includes and eager loading
- Joins for filtering and counting
- Query analysis and debugging
- Performance monitoring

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
You'll learn to recognize the N+1 query pattern where one query spawns dozens, then eliminate it using eager loading techniques. This single optimization often provides dramatic performance improvements.

## Learning Resources
- [Rails Eager Loading Guide](https://guides.rubyonrails.org/active_record_querying.html#eager-loading-associations)
- [Bullet Gem for Detection](https://github.com/flyerhzm/bullet)
