# Custom Validations

## Objective
Build custom validators to handle complex validation logic specific to your application.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations
- 02-database-models/validations
- 03-forms-validation/form-helpers

## Key Concepts
- Writing custom validation methods
- Creating reusable validator classes
- Conditional validations with `:if` and `:unless`
- Cross-model validations
- Handling validation errors properly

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
You'll learn to extend Rails validations for domain-specific rules like checking business logic, validating against external services, or enforcing complex constraints that go beyond built-in validators.

## Learning Resources
- [Rails Custom Validations](https://guides.rubyonrails.org/active_record_validations.html#custom-methods)
- [Validation API](https://api.rubyonrails.org/classes/ActiveModel/Validations.html)
