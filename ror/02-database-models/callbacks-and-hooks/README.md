# Model Callbacks and Hooks

## Objective
Learn to use Active Record callbacks to automate behavior at key points in a model's lifecycle.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 02-database-models/migrations

## Key Concepts
- Lifecycle callbacks: `before_create`, `after_create`, `before_save`, `after_update`, `before_destroy`
- Understanding callback execution order
- Conditional callbacks with `:if` and `:unless`
- Working with associated callbacks
- Avoiding common callback pitfalls and side effects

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
You'll master using callbacks to handle automatic tasks like setting defaults, validating data before save, logging changes, and cleaning up related data on deletion. This leads to cleaner controllers and more reliable business logic.

## Learning Resources
- [Rails Callbacks Guide](https://guides.rubyonrails.org/active_record_callbacks.html)
