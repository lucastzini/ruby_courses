# Exercise 1: Variables and Data Types

## Objective
Learn Ruby's variable naming conventions and basic data types used throughout Rails applications.

## Concepts to Learn
- Variable naming conventions (snake_case vs camelCase)
- Basic data types: String, Integer, Float, Boolean, Symbol
- nil vs empty vs false
- Type conversion methods

## Exercises

### Exercise 1.1: Variable Assignment and Types
Create a file `solution.rb` with the following:

```ruby
# TODO: Assign values to these variables using proper naming conventions
user_name = nil  # Assign your name as a string
user_age = nil   # Assign your age as an integer
is_admin = nil   # Assign true or false
gpa = nil        # Assign a float value

# TODO: Print the type of each variable using .class
puts user_name.class
puts user_age.class
puts is_admin.class
puts gpa.class
```

**Expected Output:**
```
String
Integer
TrueClass (or FalseClass)
Float
```

### Exercise 1.2: String Interpolation
Write code to demonstrate string interpolation:

```ruby
# TODO: Create variables for a person's details
first_name = nil
last_name = nil
age = nil

# TODO: Use string interpolation (#{}) to create a greeting
greeting = nil

puts greeting
# Expected: "Hello, John Doe! You are 25 years old."
```

### Exercise 1.3: Symbols vs Strings
Understand the difference between symbols and strings:

```ruby
# TODO: Create a symbol and a string with the same content
my_symbol = nil
my_string = nil

# TODO: Compare them and check their memory usage
puts my_symbol == my_string  # false
puts my_symbol.object_id     # Compare with my_string.object_id
```

**Key Point:** Symbols are immutable and use less memory. Rails uses symbols for hash keys and options.

## Solution

<details>
<summary>Click to reveal solution</summary>

```ruby
# Variables and Types
user_name = "John Doe"
user_age = 25
is_admin = true
gpa = 3.8

puts user_name.class   # String
puts user_age.class    # Integer
puts is_admin.class    # TrueClass
puts gpa.class         # Float

# String Interpolation
first_name = "John"
last_name = "Doe"
age = 25

greeting = "Hello, #{first_name} #{last_name}! You are #{age} years old."
puts greeting

# Symbols vs Strings
my_symbol = :name
my_string = "name"

puts my_symbol == my_string  # false
puts my_symbol.object_id     # Each symbol has same ID if created same way
puts my_string.object_id     # Strings have different IDs
```

</details>

## Key Takeaways
- Use `snake_case` for variable names in Ruby and Rails
- Strings are mutable, symbols are immutable
- Type conversion: `.to_s`, `.to_i`, `.to_f`
- nil represents the absence of a value
- Rails heavily uses symbols for configuration and hashes

## Next Steps
- Try modifying the string interpolation with different data types
- Experiment with type conversion methods
- Move on to Exercise 2: Collections (Arrays and Hashes)
