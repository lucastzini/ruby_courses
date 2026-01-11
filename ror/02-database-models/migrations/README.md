# Database Migrations

## Objective
Master database migrations to create, modify, and version-control your database schema safely.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations (basic model knowledge)

## Key Concepts
- Creating and running migrations with `rails generate migration`
- Modifying database schema (add/remove columns and tables)
- Rolling back migrations and understanding version control
- Writing efficient migrations that work across environments
- Using advanced migration features (indexes, constraints, callbacks)

## How to Use These Exercises
Run the exercises file to see migration examples:
```bash
ruby exercises.rb
```

Run the test suite:
```bash
bundle exec rspec spec/exercises_spec.rb
```

## What You'll Learn
You'll understand how Rails manages database schema changes through migrations, allowing you to safely evolve your database without losing data. Each exercise builds practical patterns for creating tables, modifying columns, handling rollbacks, and best practices for production environments.

## Learning Resources
- [Rails Migrations Guide](https://guides.rubyonrails.org/active_record_migrations.html)
- Active Record Migration API documentation
