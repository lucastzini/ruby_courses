# Ruby Syntax Fundamentals

This directory contains foundational Ruby exercises that prepare you for Rails development.

## Exercises

1. **[01-variables-and-types.md](01-variables-and-types.md)**
   - Learn variable naming conventions
   - Understand basic data types (String, Integer, Float, Boolean, Symbol)
   - Master type conversion

2. **[02-arrays-and-hashes.md](02-arrays-and-hashes.md)**
   - Create and manipulate arrays
   - Work with hashes and symbol keys
   - Master iteration methods (.each, .map, .select)

3. **[03-methods-and-blocks.md](03-methods-and-blocks.md)**
   - Define methods with parameters
   - Work with blocks and yield
   - Understand Procs and Lambdas

## How to Use These Exercises

1. Read the exercise description and concepts
2. Work through each "TODO" item in the code
3. Try to solve without looking at the solution first
4. Compare your solution with the provided solution
5. Understand any differences in approach

## Running Your Solutions

```bash
# Navigate to the exercise directory
cd /home/ltauberz/dev/ror/exercises/ruby-syntax

# Create a solution file for each exercise
ruby solution_01.rb
ruby solution_02.rb
ruby solution_03.rb
```

## Key Concepts for Rails

As you work through these exercises, keep in mind that Rails relies heavily on:

- **Hashes with Symbol Keys**: Rails uses symbols for configuration and parameters
- **Blocks and Yield**: Used in ActiveRecord queries, validations, and callbacks
- **Method Chaining**: Allows elegant query building (`.where().select().order()`)
- **Convention over Configuration**: Rails expects certain naming patterns from Ruby

## Next Steps

After completing all Ruby syntax fundamentals:
- Move to `01-fundamentals/` for Rails-specific concepts
- Learn MVC architecture
- Build your first Rails application
- Explore database modeling and migrations

## Tips

- Run each exercise multiple times to reinforce learning
- Try modifying the expected outputs
- Experiment with edge cases (empty arrays, nil values, etc.)
- Study the Rails source code to see how these concepts are used

