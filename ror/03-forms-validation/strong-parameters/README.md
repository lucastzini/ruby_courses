# Strong Parameters

## Objective
Learn to securely handle form parameters and prevent mass assignment vulnerabilities.

## Prerequisites
- 01-fundamentals/hello-rails
- 01-fundamentals/routes-and-controllers
- 03-forms-validation/form-helpers

## Key Concepts
- Using `permit` and `require` for parameter whitelisting
- Understanding mass assignment vulnerabilities
- Nested parameter handling
- Array and hash parameters
- Authorization and parameter filtering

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
You'll learn Rails' defense-in-depth approach to parameter handling, ensuring only allowed attributes can be assigned to models. This protects against attackers trying to modify unauthorized fields through form manipulation.

## Learning Resources
- [Rails Strong Parameters Guide](https://guides.rubyonrails.org/action_controller_overview.html#strong-parameters)
