# Exercise 2: Arrays and Hashes

## Objective
Master arrays and hashes, which are fundamental to Rails development.

## Concepts to Learn
- Creating and manipulating arrays
- Iterating over arrays with .each, .map, .select
- Creating and accessing hashes
- Hash with symbol keys (Rails convention)
- Common array and hash methods

## Exercises

### Exercise 2.1: Array Operations

```ruby
# TODO: Create an array of your favorite programming languages
languages = nil

# TODO: Add a new language to the end using <<
# languages << "Elixir"

# TODO: Remove the first language using .shift

# TODO: Get the length of the array
array_length = nil

# TODO: Access the element at index 1
second_language = nil

puts "Languages: #{languages.inspect}"
puts "Length: #{array_length}"
puts "Second language: #{second_language}"
```

**Expected Output:**
```
Languages: ["Ruby", "Python", "Go"]
Length: 3
Second language: "Python"
```

### Exercise 2.2: Array Iteration

```ruby
# Create an array of numbers
numbers = [1, 2, 3, 4, 5]

# TODO: Use .each to print each number doubled
numbers.each do |num|
  # TODO: Print num * 2
end

# TODO: Use .map to create a new array with each number squared
squared = nil

# TODO: Use .select to filter numbers greater than 2
filtered = nil

puts "Squared: #{squared.inspect}"
puts "Filtered (> 2): #{filtered.inspect}"
```

**Expected Output:**
```
Squared: [1, 4, 9, 16, 25]
Filtered (> 2): [3, 4, 5]
```

### Exercise 2.3: Hash Basics

```ruby
# TODO: Create a hash representing a user with keys: name, email, age
user = nil

# TODO: Access the user's email
user_email = nil

# TODO: Update the user's age to a new value
# user[:age] = ?

# TODO: Add a new key-value pair (role: "admin")

puts user.inspect
```

**Expected Output:**
```
{:name=>"John", :email=>"john@example.com", :age=>26, :role=>"admin"}
```

### Exercise 2.4: Hash Iteration

```ruby
user = { name: "Alice", email: "alice@example.com", role: "moderator" }

# TODO: Use .each to print each key-value pair
user.each do |key, value|
  # TODO: Print in format "Key: Value"
end

# TODO: Use .keys to get an array of all keys
user_keys = nil

# TODO: Use .values to get an array of all values
user_values = nil

puts "Keys: #{user_keys.inspect}"
puts "Values: #{user_values.inspect}"
```

## Solution

<details>
<summary>Click to reveal solution</summary>

```ruby
# Exercise 2.1
languages = ["Ruby", "Python", "JavaScript"]
languages << "Elixir"
languages.shift  # Removes "Ruby"
array_length = languages.length
second_language = languages[1]

puts "Languages: #{languages.inspect}"      # ["Python", "JavaScript", "Elixir"]
puts "Length: #{array_length}"              # 3
puts "Second language: #{second_language}"  # "JavaScript"

# Exercise 2.2
numbers = [1, 2, 3, 4, 5]

numbers.each do |num|
  puts num * 2  # 2, 4, 6, 8, 10
end

squared = numbers.map { |num| num ** 2 }    # [1, 4, 9, 16, 25]
filtered = numbers.select { |num| num > 2 } # [3, 4, 5]

# Exercise 2.3
user = { name: "John", email: "john@example.com", age: 25 }
user_email = user[:email]
user[:age] = 26
user[:role] = "admin"

puts user.inspect
# {:name=>"John", :email=>"john@example.com", :age=>26, :role=>"admin"}

# Exercise 2.4
user = { name: "Alice", email: "alice@example.com", role: "moderator" }

user.each do |key, value|
  puts "#{key}: #{value}"
end

user_keys = user.keys
user_values = user.values

puts "Keys: #{user_keys.inspect}"       # [:name, :email, :role]
puts "Values: #{user_values.inspect}"   # ["Alice", "alice@example.com", "moderator"]
```

</details>

## Key Takeaways
- Arrays are ordered collections accessed by index (0-based)
- Hashes are key-value pairs; use symbols as keys in Rails
- Common methods: `.each`, `.map`, `.select`, `.find`, `.any?`, `.all?`
- Use `|variable|` syntax for block parameters
- Rails uses hashes extensively for configuration and parameters

## Common Array Methods to Practice
- `.first`, `.last`, `.length`, `.size`
- `.push` (<<), `.pop`, `.shift`, `.unshift`
- `.join`, `.reverse`, `.sort`, `.uniq`

## Common Hash Methods to Practice
- `.keys`, `.values`, `.merge`, `.delete`
- `.fetch`, `.dig`, `.key?`, `.value?`
- `.select`, `.reject`, `.transform_values`

## Next Steps
- Practice converting between arrays and hashes
- Explore advanced iteration patterns
- Move on to Exercise 3: Methods and Blocks
