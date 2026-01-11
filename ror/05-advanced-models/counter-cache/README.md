# Counter Cache

## Objective
Learn to optimize queries using counter cache to efficiently track association counts.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 02-database-models/migrations
- 08-performance/n-plus-one-queries (understanding the problem)

## Key Concepts
- Counter cache callbacks and optimization
- Migration setup for counter columns
- Using `counter_cache: true` in associations
- When to use counter cache
- Maintaining accurate counts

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
You'll learn to avoid expensive COUNT queries by maintaining cached counts on parent models, dramatically improving performance for common operations like displaying post counts on a user profile.

## Learning Resources
- [Rails Counter Cache](https://guides.rubyonrails.org/association_basics.html#options-for-has-many-counter-cache)
- [Active Record Associations](https://guides.rubyonrails.org/association_basics.html)
