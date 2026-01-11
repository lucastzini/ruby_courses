# Rails Cheatsheet

Quick reference for common Rails patterns and commands.

## Rails Commands

```bash
# Create new app
rails new myapp

# Start server
rails server
rails s

# Generate files
rails generate controller Posts index show
rails g model Post title:string
rails g migration AddAuthorToPosts author:string

# Database
rails db:migrate
rails db:rollback
rails db:reset
rails db:seed

# Console
rails console
rails c

# Tests
rails test
bundle exec rspec

# View routes
rails routes

# Server information
rails about
```

## Models

```ruby
# Basic model
class Post < ApplicationRecord
  validates :title, presence: true
  has_many :comments
  belongs_to :user
  
  scope :recent, -> { order(created_at: :desc) }
end

# Find records
Post.find(1)
Post.find_by(slug: 'my-post')
Post.where(published: true)
Post.all

# Create/Update
post = Post.new(title: 'Test')
post.save

post.update(title: 'New Title')

Post.create(title: 'Quick Create')

# Delete
post.destroy
Post.delete_all
```

## Controllers

```ruby
class PostsController < ApplicationController
  before_action :set_post, only: [:show, :edit, :update, :destroy]
  before_action :authenticate_user!, except: [:index, :show]
  
  def index
    @posts = Post.all
  end
  
  def show
  end
  
  def new
    @post = Post.new
  end
  
  def create
    @post = Post.new(post_params)
    if @post.save
      redirect_to @post, notice: 'Success'
    else
      render :new
    end
  end
  
  def edit
  end
  
  def update
    if @post.update(post_params)
      redirect_to @post
    else
      render :edit
    end
  end
  
  def destroy
    @post.destroy
    redirect_to posts_url
  end
  
  private
  
  def set_post
    @post = Post.find(params[:id])
  end
  
  def post_params
    params.require(:post).permit(:title, :content)
  end
end
```

## Routes

```ruby
# config/routes.rb
Rails.application.routes.draw do
  resources :posts                    # All 7 RESTful routes
  resources :posts, only: [:index, :show]  # Only these
  resources :blogs do
    resources :posts                  # Nested routes
  end
  
  root 'posts#index'
  get '/about', to: 'pages#about'
end
```

## Views

```erb
<!-- Variables -->
<%= @post.title %>

<!-- Conditions -->
<% if @post.published? %>
  <p>Published</p>
<% end %>

<!-- Loops -->
<% @posts.each do |post| %>
  <%= post.title %>
<% end %>

<!-- Links -->
<%= link_to 'Show', post_path(@post) %>
<%= link_to 'Edit', edit_post_path(@post) %>
<%= link_to 'Delete', post_path(@post), method: :delete %>

<!-- Forms -->
<%= form_with(model: @post, local: true) do |f| %>
  <%= f.text_field :title %>
  <%= f.text_area :content %>
  <%= f.submit %>
<% end %>

<!-- Partials -->
<%= render 'post_card', post: @post %>
<%= render @posts %>
```

## Forms

```erb
<%= form_with(model: @user, local: true) do |f| %>
  <%= f.text_field :name %>
  <%= f.email_field :email %>
  <%= f.password_field :password %>
  <%= f.password_field :password_confirmation %>
  <%= f.text_area :bio %>
  <%= f.select :role, ['user', 'admin'] %>
  <%= f.check_box :subscribe %>
  <%= f.file_field :avatar %>
  <%= f.submit 'Save' %>
<% end %>
```

## Validations

```ruby
validates :title, presence: true
validates :email, uniqueness: true
validates :age, numericality: { greater_than: 18 }
validates :password, length: { minimum: 8 }
validates :role, inclusion: { in: ['admin', 'user'] }
validates :url, format: { with: URI::DEFAULT_PARSER.make_regexp }

validate :custom_validation

private
def custom_validation
  if title.include?('spam')
    errors.add(:title, 'contains spam')
  end
end
```

## Associations

```ruby
# One-to-Many
class User < ApplicationRecord
  has_many :posts
end

class Post < ApplicationRecord
  belongs_to :user
end

# One-to-One
class User < ApplicationRecord
  has_one :profile
end

class Profile < ApplicationRecord
  belongs_to :user
end

# Many-to-Many
class Student < ApplicationRecord
  has_many :enrollments
  has_many :courses, through: :enrollments
end

class Course < ApplicationRecord
  has_many :enrollments
  has_many :students, through: :enrollments
end
```

## Common Gems

```ruby
# Authentication
gem 'devise'
gem 'pundit'

# Forms
gem 'simple_form'

# Pagination
gem 'pagy'
gem 'kaminari'

# Search
gem 'ransack'
gem 'elasticsearch-rails'

# Background Jobs
gem 'sidekiq'
gem 'delayed_job_active_record'

# File Upload
gem 'aws-sdk-s3'
gem 'image_processing'

# Testing
gem 'rspec-rails'
gem 'factory_bot'
gem 'faker'

# Code Quality
gem 'rubocop'
gem 'brakeman'

# Performance
gem 'redis'
gem 'bullet'
```

## Useful Methods

```ruby
# String
'hello'.capitalize        # "Hello"
'hello world'.titleize    # "Hello World"
'hello_world'.parameterize # "hello-world"
'hello world'.truncate(5) # "hello..."
'hello'.upcase            # "HELLO"

# Array
[1, 2, 3].first           # 1
[1, 2, 3].last            # 3
[1, 2, 3].map { |n| n * 2 } # [2, 4, 6]
[1, 2, 3].select { |n| n > 1 } # [2, 3]
[1, 1, 2].uniq            # [1, 2]

# Hash
{ a: 1 }.keys             # [:a]
{ a: 1 }.values           # [1]
{ a: 1 }.merge(b: 2)      # { a: 1, b: 2 }

# Time
Time.now
Date.today
1.day.ago
2.weeks.from_now
```

## Debugging

```ruby
# Print to console
puts @variable
p @variable
pp @variable  # Pretty print

# Log to log file
Rails.logger.info "Message: #{value}"

# Debug helper (in views)
<%= debug(@variable) %>

# Binding pry (add gem 'pry' to Gemfile)
binding.pry  # Debugger breakpoint
```

## Common Errors and Solutions

### Rails Conventions
- Models: Singular (Post)
- Controllers: Plural (PostsController)
- Tables: Plural (posts)
- Foreign keys: singular_id (post_id)

### Params Access
```ruby
params[:id]                    # From URL
params[:post][:title]          # From form
params.require(:post).permit(:title)  # Strong params
```

### Status Codes
```ruby
render json: @post, status: :ok              # 200
render json: @post, status: :created         # 201
render json: {error: 'Not found'}, status: :not_found  # 404
render json: {error: 'Unauthorized'}, status: :unauthorized  # 401
```

