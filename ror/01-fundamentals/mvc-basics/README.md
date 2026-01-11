# MVC Architecture Basics

## Objective
Deep dive into the Model-View-Controller pattern that is the foundation of Rails applications.

## What is MVC?

The Model-View-Controller pattern separates an application into three interconnected components:

```
User Request
    ↓
  ROUTER
    ↓
CONTROLLER ← Receives request, calls model, passes data to view
    ↓
  MODEL   ← Business logic, data validation, database interaction
    ↓
  VIEW    ← Renders HTML using data from controller
    ↓
User Response
```

## The Three Components

### 1. Model (M)
**Location:** `app/models/`

**Responsibility:** Business logic and data persistence

The model represents your data and contains the business logic for your application. It communicates with the database and validates data.

Example: `app/models/user.rb`
```ruby
class User < ApplicationRecord
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true

  def full_greeting
    "Welcome, #{name}!"
  end
end
```

### 2. View (V)
**Location:** `app/views/`

**Responsibility:** Present data to the user

Views are typically ERB (Embedded Ruby) templates that generate HTML. They receive data from controllers and display it to users.

Example: `app/views/users/show.html.erb`
```erb
<h1><%= @user.full_greeting %></h1>
<p>Email: <%= @user.email %></p>
```

### 3. Controller (C)
**Location:** `app/controllers/`

**Responsibility:** Handle requests and coordinate Model/View interaction

Controllers receive HTTP requests, retrieve or modify data using models, and tell views what to render.

Example: `app/controllers/users_controller.rb`
```ruby
class UsersController < ApplicationController
  def show
    @user = User.find(params[:id])
  end
end
```

## How MVC Works: Complete Example

### Step 1: Define the Model

```ruby
# app/models/article.rb
class Article < ApplicationRecord
  validates :title, presence: true
  validates :content, presence: true
  validates :author, presence: true

  def summary
    content.truncate(100)
  end
end
```

### Step 2: Create a Database Migration

```bash
rails generate model Article title:string content:text author:string
rails db:migrate
```

### Step 3: Define the Controller

```ruby
# app/controllers/articles_controller.rb
class ArticlesController < ApplicationController
  def index
    @articles = Article.all
  end

  def show
    @article = Article.find(params[:id])
  end

  def new
    @article = Article.new
  end

  def create
    @article = Article.new(article_params)
    
    if @article.save
      redirect_to @article, notice: 'Article created!'
    else
      render :new
    end
  end

  private

  def article_params
    params.require(:article).permit(:title, :content, :author)
  end
end
```

### Step 4: Define the Views

**List view:** `app/views/articles/index.html.erb`
```erb
<h1>Articles</h1>

<ul>
  <% @articles.each do |article| %>
    <li>
      <%= link_to article.title, article %>
      <p><%= article.author %></p>
    </li>
  <% end %>
</ul>

<%= link_to 'New Article', new_article_path %>
```

**Show view:** `app/views/articles/show.html.erb`
```erb
<h1><%= @article.title %></h1>
<p><strong>By:</strong> <%= @article.author %></p>
<p><%= @article.content %></p>
<%= link_to 'Back', articles_path %>
```

**Form view:** `app/views/articles/new.html.erb`
```erb
<h1>New Article</h1>

<%= form_with(model: @article, local: true) do |form| %>
  <% if @article.errors.any? %>
    <div id="error_explanation">
      <h2><%= pluralize(@article.errors.count, "error") %></h2>
      <ul>
        <% @article.errors.full_messages.each do |message| %>
          <li><%= message %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div class="field">
    <%= form.label :title %>
    <%= form.text_field :title %>
  </div>

  <div class="field">
    <%= form.label :content %>
    <%= form.text_area :content %>
  </div>

  <div class="field">
    <%= form.label :author %>
    <%= form.text_field :author %>
  </div>

  <div class="actions">
    <%= form.submit "Create Article" %>
  </div>
<% end %>
```

### Step 5: Configure Routes

```ruby
# config/routes.rb
Rails.application.routes.draw do
  resources :articles
end
```

This creates 7 RESTful routes:
- GET /articles → articles#index
- GET /articles/new → articles#new
- POST /articles → articles#create
- GET /articles/:id → articles#show
- GET /articles/:id/edit → articles#edit
- PATCH/PUT /articles/:id → articles#update
- DELETE /articles/:id → articles#destroy

## Data Flow Example

**User visits:** `http://localhost:3000/articles/1`

1. **Router** matches the URL to `articles#show` with `params[:id] = 1`
2. **Controller** (`ArticlesController#show`) executes:
   ```ruby
   @article = Article.find(params[:id])
   ```
3. **Model** (`Article`) finds the record from the database
4. **View** (`show.html.erb`) renders HTML using `@article`
5. **HTML** is sent back to the user's browser

## Key Conventions

| Component | Convention |
|-----------|-----------|
| Model | Singular, CamelCase: `User`, `Article` |
| Table | Plural, snake_case: `users`, `articles` |
| Controller | Plural, CamelCase: `UsersController` |
| Action | Snake_case: `show`, `create`, `delete` |
| View | `{action}.html.erb` in `{plural_name}/` |

## Hands-On Exercise

### Create a Blog Application

1. Generate a new Rails app: `rails new blog`
2. Generate the Post model: `rails generate model Post title:string content:text`
3. Run migration: `rails db:migrate`
4. Generate the controller: `rails generate controller posts index show new create`
5. Implement:
   - Model validations (title and content must be present)
   - Controller actions (index, show, new, create)
   - Views for listing posts, showing a single post, and creating a post
   - Routes using `resources :posts`

### Challenge
- Add an `edit` and `update` action to modify existing posts
- Add a `delete` action to remove posts
- Add an `author` field and display it in views
- Add validations for the author field

## Next Steps

1. Complete the Blog exercise above
2. Study the Rails console to interact with models:
   ```bash
   rails console
   article = Article.new(title: "Test", content: "Content", author: "Me")
   article.valid?
   article.save
   ```
3. Practice creating models with different attributes
4. Move on to **routes-and-controllers/** for advanced routing patterns
5. Continue to **views-and-templates/** for template mastery

