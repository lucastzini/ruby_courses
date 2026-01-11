# Rails Routing and Controllers Guide

## Objective
Master URL routing and HTTP request handling in Rails applications.

## Understanding Routes

Routes map HTTP requests to controller actions. They're defined in `config/routes.rb`.

### Basic Route Syntax

```ruby
# Map a GET request to a specific action
get 'pages/home'        # GET /pages/home → pages#home

# Map multiple HTTP verbs
post 'articles'         # POST /articles → articles#create
put 'articles/:id'      # PUT /articles/:id → articles#update
delete 'articles/:id'   # DELETE /articles/:id → articles#destroy

# Named routes for generating URLs
get 'home', to: 'pages#home', as: :home_page
# Generates: home_page_path, home_page_url
```

### RESTful Routes (Most Important)

```ruby
# Create all 7 RESTful routes with one line
resources :posts

# This generates:
# GET     /posts              → posts#index   (list all)
# GET     /posts/new          → posts#new     (show form)
# POST    /posts              → posts#create  (save new)
# GET     /posts/:id          → posts#show    (view one)
# GET     /posts/:id/edit     → posts#edit    (show edit form)
# PATCH   /posts/:id          → posts#update  (save changes)
# DELETE  /posts/:id          → posts#destroy (delete)
```

### Advanced Routing Patterns

```ruby
# Nested resources (blogs have many posts)
resources :blogs do
  resources :posts
end
# Generates: /blogs/:blog_id/posts, /blogs/:blog_id/posts/:id

# Shallow routes (cleaner URLs)
resources :blogs do
  resources :posts, shallow: true
end

# Singular resource (user profile)
resource :profile  # Note: singular

# Route constraints
resources :posts, only: [:index, :show]  # Only these actions
resources :users, except: [:destroy]      # All except destroy

# Custom actions
resources :posts do
  member do
    patch :publish    # PATCH /posts/:id/publish
    get :view_count   # GET /posts/:id/view_count
  end
  
  collection do
    get :archived     # GET /posts/archived
  end
end

# Scoped routes
scope '/admin' do
  resources :users
end
# Generates: /admin/users

# Module namespacing
namespace :admin do
  resources :users
  resources :posts
end
# Generates: /admin/users, needs admin/users_controller.rb
```

## Controllers Deep Dive

### Controller Structure

```ruby
class PostsController < ApplicationController
  # Filters run before/after actions
  before_action :set_post, only: [:show, :edit, :update, :destroy]
  
  # List all posts
  def index
    @posts = Post.all
  end
  
  # Show a single post
  def show
    # @post is set by before_action
  end
  
  # Show form for creating a new post
  def new
    @post = Post.new
  end
  
  # Save the new post
  def create
    @post = Post.new(post_params)
    
    if @post.save
      redirect_to @post, notice: 'Post created!'
    else
      render :new
    end
  end
  
  # Show edit form
  def edit
  end
  
  # Update the post
  def update
    if @post.update(post_params)
      redirect_to @post, notice: 'Post updated!'
    else
      render :edit
    end
  end
  
  # Delete a post
  def destroy
    @post.destroy
    redirect_to posts_url, notice: 'Post destroyed!'
  end
  
  private
  
  # Set the @post variable for single post actions
  def set_post
    @post = Post.find(params[:id])
  end
  
  # Strong parameters (security)
  def post_params
    params.require(:post).permit(:title, :content, :category)
  end
end
```

### Filters and Callbacks

```ruby
class AdminController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_admin!
  
  private
  
  def authenticate_user!
    redirect_to login_path unless current_user
  end
  
  def authorize_admin!
    redirect_to home_path unless current_user.admin?
  end
end
```

### Working with Parameters

```ruby
class SearchController < ApplicationController
  def search
    # URL: /search?q=ruby&category=tutorials
    query = params[:q]           # "ruby"
    category = params[:category] # "tutorials"
    
    # From nested routes
    # URL: /blogs/5/posts/10
    blog_id = params[:blog_id]   # "5"
    post_id = params[:id]        # "10"
    
    # Strong parameters (for forms)
    user_params = params.require(:user).permit(:name, :email)
    # params.require(:user) ensures :user key exists
    # .permit(:name, :email) only allows these fields
  end
end
```

### Redirects and Renders

```ruby
class PostsController < ApplicationController
  def create
    @post = Post.new(post_params)
    
    if @post.save
      # Redirect: sends a new HTTP request
      redirect_to @post, notice: 'Created!'
      
      # Redirect to action in same controller
      redirect_to :action => 'show', :id => @post.id
      
      # Redirect to external URL
      redirect_to 'http://example.com'
    else
      # Render: shows a view without a new request
      render :new
      
      # Render different action's template
      render action: 'new'
      
      # Render inline
      render inline: '<h1>Oops!</h1>'
      
      # Render JSON
      render json: { error: 'Invalid' }, status: :bad_request
    end
  end
end
```

## Common HTTP Status Codes

```ruby
# Success
render json: @post, status: :ok           # 200
render json: @post, status: :created      # 201

# Redirect
redirect_to @post, status: :moved_permanently  # 301

# Client error
render json: { error: 'Not found' }, status: :not_found      # 404
render json: { error: 'Unauthorized' }, status: :unauthorized # 401

# Server error
render json: { error: 'Server error' }, status: :internal_server_error # 500
```

## Debugging Routes

```bash
# View all routes in your application
rails routes

# Filter routes
rails routes | grep posts

# Show detailed route information
rails routes -c posts
```

## Hands-On Exercise: Building a Blog

### Step 1: Create the Rails app
```bash
rails new blog_app
cd blog_app
```

### Step 2: Generate models and controllers
```bash
rails generate model Post title:string content:text author:string
rails generate model Comment content:text post:references
rails db:migrate
```

### Step 3: Set up routes
```ruby
# config/routes.rb
Rails.application.routes.draw do
  root 'posts#index'
  resources :posts do
    resources :comments, only: [:create, :destroy]
  end
end
```

### Step 4: Implement models
```ruby
# app/models/post.rb
class Post < ApplicationRecord
  validates :title, presence: true
  validates :content, presence: true
  
  has_many :comments, dependent: :destroy
end

# app/models/comment.rb
class Comment < ApplicationRecord
  belongs_to :post
  validates :content, presence: true
end
```

### Step 5: Implement controllers
Create `app/controllers/posts_controller.rb` and `app/controllers/comments_controller.rb` with full CRUD operations.

### Step 6: Create views
Create templates for index, show, new, edit for posts and create for comments.

## Challenge: Advanced Routing Exercise

1. Create nested comments on posts
2. Add custom routes for publishing/unpublishing posts
3. Implement a search endpoint
4. Add pagination to the index page
5. Create an admin namespace with resource management

## Next Steps

- Master the Rails console for model interaction
- Learn about validations in models
- Study database associations
- Move on to **views-and-templates/** for template mastery

