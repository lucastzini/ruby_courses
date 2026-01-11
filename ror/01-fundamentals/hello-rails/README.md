# Hello Rails: Your First Application

## Objective
Create your first Rails application and understand the basic project structure.

## Prerequisites
- Ruby 3.0+ installed
- Rails 7.0+ installed
- Basic Ruby knowledge (from exercises/ruby-syntax/)

## Installation Check

```bash
# Check Ruby version
ruby --version
# Should output: ruby 3.x.x

# Check Rails version
rails --version
# Should output: Rails 7.x.x
```

## Step 1: Generate a New Rails Application

```bash
# Create a new Rails app named 'hello_rails'
rails new hello_rails

# Navigate into the app directory
cd hello_rails
```

## Step 2: Explore the Project Structure

```
hello_rails/
├── app/                    # Your application code
│   ├── controllers/        # Request handlers
│   ├── models/            # Business logic
│   ├── views/             # HTML templates
│   └── assets/            # CSS, JavaScript, images
├── config/                # Configuration files
│   ├── routes.rb          # URL routing
│   └── database.yml       # Database settings
├── db/                    # Database migrations
│   └── migrate/           # Database changes
├── Gemfile                # Ruby dependencies
├── Rakefile               # Rails tasks
└── config.ru              # Server configuration
```

## Step 3: Generate Your First Controller

```bash
# Generate a controller named 'Pages' with an action 'home'
rails generate controller pages home

# This creates:
# - app/controllers/pages_controller.rb
# - app/views/pages/home.html.erb
# - config/routes.rb (with a new route)
```

## Step 4: Update the Route

Open `config/routes.rb` and find the route. It should look like:

```ruby
Rails.application.routes.draw do
  get 'pages/home'
end
```

To make the home page your root page, update it to:

```ruby
Rails.application.routes.draw do
  root 'pages#home'
  get 'pages/home'
end
```

## Step 5: Update the View

Edit `app/views/pages/home.html.erb`:

```erb
<h1>Welcome to Rails!</h1>
<p>This is your first Rails application.</p>
<p>The time is now: <%= Time.now %></p>
```

## Step 6: Run the Server

```bash
# Start the Rails development server
rails server

# Or use shorthand
rails s
```

Visit `http://localhost:3000` in your browser. You should see your welcome page!

## Step 7: Create Another Page

```bash
# Generate another action
rails generate controller pages about

# This creates app/views/pages/about.html.erb
```

Update `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  root 'pages#home'
  get 'pages/home'
  get 'pages/about'
  # Or use a more concise syntax:
  # get 'pages/:action', to: 'pages#:action'
end
```

Update `app/views/pages/about.html.erb`:

```erb
<h1>About This App</h1>
<p>This is a learning project to understand Rails fundamentals.</p>
<%= link_to 'Back Home', pages_home_path %>
```

Visit `http://localhost:3000/pages/about` to see your new page!

## Key Concepts

### Controllers
Controllers handle the request logic. In `app/controllers/pages_controller.rb`:

```ruby
class PagesController < ApplicationController
  def home
    # Instance variables are available in views
    @message = "Hello from the controller!"
  end

  def about
  end
end
```

### Views
Views (ERB templates) render HTML with embedded Ruby:

```erb
<h1><%= @message %></h1>
<p>The current time is: <%= Time.now.strftime("%I:%M %p") %></p>

<% if @message.present? %>
  <p>Message present: <%= @message %></p>
<% end %>
```

### Routes
The router maps URLs to controller actions:

```ruby
get 'pages/home'        # GET /pages/home routes to PagesController#home
get 'pages/:id'         # :id is a dynamic parameter
resources :posts        # Creates 7 RESTful routes for posts
```

## Challenge Exercises

### Exercise 1: Add a Contact Page
- Create a new action `contact` in the Pages controller
- Create a view with a contact form
- Add a route for it
- Add navigation links between pages

### Exercise 2: Dynamic Content
- Modify the `home` action to set an instance variable `@current_user`
- Display this in your view
- Use conditionals to show different content based on whether a user is logged in

### Exercise 3: URL Parameters
- Create an action that accepts a parameter like `name`
- Modify the route to use `:name` parameter
- Display a personalized greeting based on the URL parameter

## Common Rails Commands

```bash
# Start the server
rails server

# Generate a new controller
rails generate controller name action1 action2

# Generate a new model
rails generate model user name:string email:string

# Run database migrations
rails db:migrate

# View available routes
rails routes

# Stop the server
# Press Ctrl+C

# Delete a generated file
rails destroy controller pages
```

## Next Steps

1. Create at least 3 different pages with different content
2. Add navigation links between pages
3. Experiment with instance variables and views
4. Move on to **mvc-basics/** to deeper understanding of the MVC pattern
5. Continue to **routes-and-controllers/** to master routing

## Troubleshooting

### Port Already in Use
```bash
# Use a different port
rails server -p 3001
```

### Database Issues
```bash
# Reset the database
rails db:reset
```

### Need to Clear Cache
```bash
# Restart the server (Ctrl+C then rails s)
# Or clear temporary files
rails tmp:clear
```

