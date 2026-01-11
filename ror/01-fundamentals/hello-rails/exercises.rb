# Hello Rails - Exercises
# Learn the basics of Rails application structure and first steps

# Exercise 1: Rails App Setup
# Tasks:
# 1. Generate a new Rails app: rails new hello_world_app
# 2. Navigate to the app: cd hello_world_app
# 3. Start server: rails server (or rails s)
# 4. Visit http://localhost:3000
# 5. Examine Gemfile, config/routes.rb, app/ directories

class HelloRailsExercise1
  def self.app_structure
    {
      "app" => "Application code (models, controllers, views)",
      "config" => "Configuration files",
      "db" => "Database and migrations",
      "Gemfile" => "Ruby gem dependencies",
      "config/routes.rb" => "URL routing rules",
      "app/controllers" => "Request handlers",
      "app/models" => "Database objects",
      "app/views" => "HTML templates"
    }
  end
end

# Exercise 2: Generate Your First Controller
# Tasks:
# 1. Generate controller: rails generate controller Pages home about
# 2. Add routes in config/routes.rb:
#    get 'pages/home'
#    get 'pages/about'
# 3. Create views: app/views/pages/home.html.erb
# 4. Add content to views
# 5. Visit http://localhost:3000/pages/home

class HelloRailsExercise2
  def self.generate_command
    "rails generate controller Pages home about"
  end

  def self.routes_example
    <<~RUBY
      Rails.application.routes.draw do
        get 'pages/home'
        get 'pages/about'
        root 'pages#home'
      end
    RUBY
  end

  def self.controller_template
    <<~RUBY
      class PagesController < ApplicationController
        def home
          @title = "Home Page"
        end

        def about
          @title = "About Page"
        end
      end
    RUBY
  end

  def self.view_template
    <<~ERB
      <h1><%= @title %></h1>
      <p>Welcome to Rails!</p>
      <%= link_to 'Home', pages_home_path %>
      <%= link_to 'About', pages_about_path %>
    ERB
  end
end

# Exercise 3: Add Dynamic Content
# Tasks:
# 1. Create instance variables in controller (@name, @products, etc)
# 2. Use ERB tags in views: <%= @variable %>
# 3. Add conditionals: <% if @condition %>
# 4. Add loops: <% @items.each do |item| %>

class HelloRailsExercise3
  def self.controller_with_data
    <<~RUBY
      class ProductsController < ApplicationController
        def index
          @products = [
            { id: 1, name: 'Laptop', price: 999 },
            { id: 2, name: 'Phone', price: 699 },
            { id: 3, name: 'Tablet', price: 399 }
          ]
          @total_products = @products.length
        end

        def show
          @products = [
            { id: 1, name: 'Laptop', price: 999 },
            { id: 2, name: 'Phone', price: 699 }
          ]
          product_id = params[:id].to_i
          @product = @products.find { |p| p[:id] == product_id }
        end
      end
    RUBY
  end

  def self.view_with_erb
    <<~ERB
      <h1>Products</h1>
      <p>Total: <%= @total_products %></p>

      <ul>
        <% @products.each do |product| %>
          <li>
            <%= product[:name] %> - $<%= product[:price] %>
            <%= link_to 'View', product_path(product[:id]) %>
          </li>
        <% end %>
      </ul>
    ERB
  end
end

# Exercise 4: Create Links and Navigation
# Tasks:
# 1. Use link_to helper: <%= link_to 'Text', path_helper %>
# 2. Use path helpers: root_path, pages_home_path
# 3. Create navigation bar in layout
# 4. Add active state styling

class HelloRailsExercise4
  def self.link_examples
    <<~ERB
      <!-- Simple link -->
      <%= link_to 'Home', root_path %>
      <%= link_to 'About', pages_about_path %>

      <!-- Link with parameters -->
      <%= link_to 'Show', product_path(1) %>
      <%= link_to 'Show', product_path(@product.id) %>

      <!-- Link with CSS class -->
      <%= link_to 'Edit', edit_post_path(@post), class: 'btn btn-primary' %>

      <!-- Delete link -->
      <%= link_to 'Delete', post_path(@post), method: :delete, data: { confirm: 'Sure?' } %>
    ERB
  end

  def self.layout_navigation
    <<~ERB
      <!-- app/views/layouts/application.html.erb -->
      <!DOCTYPE html>
      <html>
        <head>
          <title>Rails App</title>
        </head>
        <body>
          <nav>
            <ul>
              <li><%= link_to 'Home', root_path %></li>
              <li><%= link_to 'About', pages_about_path %></li>
              <li><%= link_to 'Products', products_path %></li>
            </ul>
          </nav>

          <main>
            <%= yield %>
          </main>
        </body>
      </html>
    ERB
  end
end

# Exercise 5: Working with URL Parameters
# Tasks:
# 1. Access params in controller: params[:id], params[:search]
# 2. Pass parameters in URL: /users/1, /search?q=term
# 3. Use params for filtering/display

class HelloRailsExercise5
  def self.params_example
    <<~RUBY
      class SearchController < ApplicationController
        def index
          @query = params[:q]
          @results = search_products(@query) if @query.present?
        end

        def user
          @user_id = params[:id]
          @user = find_user(@user_id)
        end

        private

        def search_products(query)
          [
            { name: 'Product 1', desc: 'Matches ' + query },
            { name: 'Product 2', desc: 'Also matches ' + query }
          ]
        end

        def find_user(id)
          { id: id, name: "User #{id}" }
        end
      end
    RUBY
  end

  def self.routes_with_params
    <<~RUBY
      Rails.application.routes.draw do
        get 'search', to: 'search#index'
        get 'user/:id', to: 'search#user'
        get 'products/:id', to: 'products#show'
      end
    RUBY
  end

  def self.view_with_params
    <<~ERB
      <h1>Search Results</h1>
      <p>Query: <%= @query %></p>

      <% if @results.present? %>
        <ul>
          <% @results.each do |result| %>
            <li><%= result[:name] %> - <%= result[:desc] %></li>
          <% end %>
        </ul>
      <% else %>
        <p>No results found</p>
      <% end %>
    ERB
  end
end

# Exercise 6: Create a Multi-Page Application
# Tasks:
# 1. Generate multiple controllers
# 2. Create 5+ pages with different content
# 3. Set up navigation between pages
# 4. Use layouts and partials
# 5. Deploy to Heroku

class HelloRailsExercise6
  def self.multi_controller_setup
    [
      "rails generate controller Pages home about contact services",
      "rails generate controller Products index show",
      "rails generate controller Blog posts index show"
    ]
  end

  def self.complete_routes
    <<~RUBY
      Rails.application.routes.draw do
        root 'pages#home'

        get 'pages/about'
        get 'pages/contact'
        get 'pages/services'

        resources :products
        resources :blog_posts, path: 'blog'
      end
    RUBY
  end

  def self.deployment_steps
    [
      "1. Create Procfile: web: bundle exec rails server -p $PORT",
      "2. Push to GitHub: git push origin main",
      "3. Create Heroku app: heroku create app-name",
      "4. Deploy: git push heroku main",
      "5. Run migrations: heroku run rails db:migrate"
    ]
  end
end

# ===== SOLUTIONS =====

# Solution 1: Basic controller and view
def solution_1
  puts "1. rails new hello_world_app"
  puts "2. cd hello_world_app"
  puts "3. rails generate controller Pages home about"
  puts "4. Add routes to config/routes.rb"
  puts "5. Create views in app/views/pages/"
  puts "6. rails server"
  puts "7. Visit http://localhost:3000"
end

# Solution 2: With data and links
def solution_2
  puts HelloRailsExercise3.controller_with_data
  puts "\n"
  puts HelloRailsExercise4.link_examples
end

# Solution 3: URL parameters
def solution_3
  puts HelloRailsExercise5.params_example
  puts "\n"
  puts HelloRailsExercise5.view_with_params
end

if __FILE__ == $0
  puts "===== HELLO RAILS EXERCISES ====="
  puts "\nExercise 1: App Structure"
  puts HelloRailsExercise1.app_structure
end
