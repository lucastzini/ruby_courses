# Caching Strategies

## Objective
Implement various caching techniques to reduce database load and improve response times.

## Prerequisites
- 01-fundamentals/hello-rails
- 08-performance/n-plus-one-queries

## Key Concepts
- Fragment caching in views
- Action caching for full responses
- Query result caching
- Cache expiration and invalidation
- Rails.cache and cache stores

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
You'll master caching strategies at multiple levels - view fragments, full actions, and query results - dramatically improving application performance while maintaining data freshness.

## Learning Resources
- [Rails Caching Guide](https://guides.rubyonrails.org/caching_with_rails.html)
- [Cache Store Options](https://guides.rubyonrails.org/caching_with_rails.html#cache-stores)
