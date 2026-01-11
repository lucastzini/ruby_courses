# Exercise 3: Methods and Blocks

## Objective
Learn how to define methods and work with blocks, essential for Rails callbacks and iteration.

## Concepts to Learn
- Defining methods with parameters and return values
- Default parameters
- Optional parameters and splat operator
- Blocks and yield
- Procs and lambdas
- Method chaining

## Exercises

### Exercise 3.1: Basic Methods

```ruby
# TODO: Define a method that takes a name and returns a greeting
def greet(name)
  # TODO: Return a greeting string using the name parameter
end

# TODO: Define a method with a default parameter
def welcome(name = "Guest")
  # TODO: Return a welcome message
end

# TODO: Call both methods
puts greet("Alice")
puts welcome()
puts welcome("Bob")
```

**Expected Output:**
```
Hello, Alice!
Welcome, Guest!
Welcome, Bob!
```

### Exercise 3.2: Multiple Parameters and Return Values

```ruby
# TODO: Define a method that calculates the area of a rectangle
def calculate_area(width, height)
  # TODO: Return width * height
end

# TODO: Define a method that returns multiple values as an array
def get_user_info(user_id)
  # Return [name, email, age] for a given user_id
  # TODO: Return something like ["John Doe", "john@example.com", 25]
end

# TODO: Call calculate_area and print the result
area = calculate_area(5, 10)
puts "Area: #{area}"

# TODO: Call get_user_info and destructure the return values
name, email, age = get_user_info(1)
puts "User: #{name}, #{email}, #{age}"
```

**Expected Output:**
```
Area: 50
User: John Doe, john@example.com, 25
```

### Exercise 3.3: Working with Blocks

```ruby
# TODO: Define a method that accepts a block
def perform_action(name)
  puts "Starting #{name}..."
  yield  # TODO: Call the block that was passed to this method
  puts "Finished #{name}!"
end

# TODO: Call perform_action with a block
perform_action("update") do
  puts "Updating the database..."
end

# TODO: Define a method that works with a block and parameters
def process_numbers(numbers)
  numbers.each do |num|
    yield(num) if block_given?
  end
end

# TODO: Use process_numbers with a block
process_numbers([1, 2, 3]) do |num|
  puts "Number: #{num * 2}"
end
```

**Expected Output:**
```
Starting update...
Updating the database...
Finished update!
Number: 2
Number: 4
Number: 6
```

### Exercise 3.4: Procs and Lambdas

```ruby
# Create a Proc
my_proc = Proc.new { |name| "Hello from Proc, #{name}!" }

# TODO: Call the proc
result = my_proc.call("Alice")
puts result

# Create a Lambda
my_lambda = lambda { |age| age >= 18 ? "Adult" : "Minor" }

# TODO: Call the lambda
puts my_lambda.call(25)
puts my_lambda.call(15)

# TODO: Use lambdas with .select
numbers = [1, 2, 3, 4, 5, 6]
is_even = lambda { |num| num.even? }
even_numbers = numbers.select(&is_even)
puts "Even numbers: #{even_numbers.inspect}"
```

**Expected Output:**
```
Hello from Proc, Alice!
Adult
Minor
Even numbers: [2, 4, 6]
```

## Solution

<details>
<summary>Click to reveal solution</summary>

```ruby
# Exercise 3.1
def greet(name)
  "Hello, #{name}!"
end

def welcome(name = "Guest")
  "Welcome, #{name}!"
end

puts greet("Alice")
puts welcome()
puts welcome("Bob")

# Exercise 3.2
def calculate_area(width, height)
  width * height
end

def get_user_info(user_id)
  ["John Doe", "john@example.com", 25]
end

area = calculate_area(5, 10)
puts "Area: #{area}"

name, email, age = get_user_info(1)
puts "User: #{name}, #{email}, #{age}"

# Exercise 3.3
def perform_action(name)
  puts "Starting #{name}..."
  yield
  puts "Finished #{name}!"
end

perform_action("update") do
  puts "Updating the database..."
end

def process_numbers(numbers)
  numbers.each do |num|
    yield(num) if block_given?
  end
end

process_numbers([1, 2, 3]) do |num|
  puts "Number: #{num * 2}"
end

# Exercise 3.4
my_proc = Proc.new { |name| "Hello from Proc, #{name}!" }
result = my_proc.call("Alice")
puts result

my_lambda = lambda { |age| age >= 18 ? "Adult" : "Minor" }
puts my_lambda.call(25)
puts my_lambda.call(15)

numbers = [1, 2, 3, 4, 5, 6]
is_even = lambda { |num| num.even? }
even_numbers = numbers.select(&is_even)
puts "Even numbers: #{even_numbers.inspect}"
```

</details>

## Key Takeaways
- Methods are reusable blocks of code defined with `def`
- Methods can have parameters with default values
- `return` is optional; the last expression is returned
- `yield` calls a block passed to a method
- `block_given?` checks if a block was passed
- Lambdas are stricter than Procs (arity checking, return behavior)
- Rails uses blocks extensively in ActiveRecord and controllers

## Common Patterns in Rails

### Callbacks with Blocks
```ruby
User.all.each do |user|
  puts user.name
end
```

### Scope Definition
```ruby
scope :active, -> { where(status: 'active') }
```

### Model Validation
```ruby
validates :email, presence: true
```

## Next Steps
- Practice writing methods with different signatures
- Explore Proc vs Lambda differences
- Study how Rails uses blocks in migrations and associations
- Move on to Exercise 4: Classes and Inheritance

