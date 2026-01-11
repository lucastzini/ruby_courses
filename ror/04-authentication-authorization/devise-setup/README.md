# Authentication and Authorization Guide

## Objective
Implement secure user authentication and role-based access control.

## Using Devise Gem (Recommended)

### Installation

```bash
# Add to Gemfile
gem 'devise'

# Run installation
rails generate devise:install
rails generate devise User
rails db:migrate
```

### Devise Setup

```ruby
# app/models/user.rb
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  has_many :posts
end
```

### Authentication in Controllers

```ruby
class PostsController < ApplicationController
  before_action :authenticate_user!  # Require login
  before_action :set_post, only: [:show, :edit, :update, :destroy]
  
  def create
    @post = current_user.posts.build(post_params)
    @post.save
  end
  
  private
  
  def set_post
    @post = Post.find(params[:id])
  end
end
```

### Devise Views

```bash
# Generate Devise views for customization
rails generate devise:views
```

### Check Authentication Status

```erb
<!-- In any view -->
<% if user_signed_in? %>
  <p>Welcome, <%= current_user.name %></p>
  <%= link_to 'Sign Out', destroy_user_session_path, method: :delete %>
<% else %>
  <%= link_to 'Sign In', new_user_session_path %>
  <%= link_to 'Sign Up', new_user_registration_path %>
<% end %>
```

## Building Custom Authentication

### User Model with Secure Password

```ruby
# Gemfile
gem 'bcrypt'

# Model
class User < ApplicationRecord
  has_secure_password
  
  validates :email, presence: true, uniqueness: true
  validates :password, presence: true, length: { minimum: 8 }
end
```

### Sessions Controller

```ruby
# app/controllers/sessions_controller.rb
class SessionsController < ApplicationController
  def new
  end
  
  def create
    @user = User.find_by(email: params[:email])
    
    if @user&.authenticate(params[:password])
      session[:user_id] = @user.id
      redirect_to root_path, notice: 'Signed in successfully'
    else
      flash.now[:alert] = 'Invalid email or password'
      render :new
    end
  end
  
  def destroy
    session[:user_id] = nil
    redirect_to root_path, notice: 'Signed out successfully'
  end
end

# routes.rb
resources :sessions, only: [:new, :create]
delete 'logout', to: 'sessions#destroy'
```

### Login Form

```erb
<!-- app/views/sessions/new.html.erb -->
<h1>Sign In</h1>

<%= form_with url: sessions_path, local: true do |form| %>
  <div>
    <%= form.label :email %>
    <%= form.email_field :email, required: true %>
  </div>
  
  <div>
    <%= form.label :password %>
    <%= form.password_field :password, required: true %>
  </div>
  
  <div>
    <%= form.submit 'Sign In' %>
  </div>
<% end %>
```

## Authorization (Access Control)

### Simple Role-Based Authorization

```ruby
# Add role to User model
class User < ApplicationRecord
  enum role: { user: 0, moderator: 1, admin: 2 }
  
  def admin?
    role == 'admin'
  end
  
  def moderator?
    role == 'moderator'
  end
end

# Controller
class PostsController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_admin!, only: [:destroy]
  
  private
  
  def authorize_admin!
    redirect_to root_path unless current_user.admin?
  end
end
```

### Pundit Gem (Recommended)

```bash
# Add to Gemfile
gem 'pundit'

# Generate policies
rails generate pundit:install
```

```ruby
# app/policies/post_policy.rb
class PostPolicy < ApplicationPolicy
  def index?
    true  # Everyone can list posts
  end
  
  def show?
    true  # Everyone can see a post
  end
  
  def create?
    user.present?  # Must be logged in
  end
  
  def update?
    user.present? && (user == record.author || user.admin?)
  end
  
  def destroy?
    user.present? && (user == record.author || user.admin?)
  end
end

# Use in controller
class PostsController < ApplicationController
  include Pundit::Authorization
  
  before_action :authenticate_user!
  before_action :set_post, only: [:show, :edit, :update, :destroy]
  
  def edit
    authorize @post
  end
  
  def update
    authorize @post
    @post.update(post_params)
  end
end

# Use in view
<% if policy(@post).update? %>
  <%= link_to 'Edit', edit_post_path(@post) %>
<% end %>
```

## Password Reset

### With Devise
Devise handles this automatically. Users get password reset links via email.

### Custom Password Reset

```ruby
# Add reset token to User model
class User < ApplicationRecord
  has_secure_password
  
  def reset_password_token!
    update(
      reset_password_token: SecureRandom.hex(32),
      reset_password_sent_at: Time.current
    )
  end
  
  def reset_password_token_valid?
    reset_password_sent_at > 24.hours.ago
  end
  
  def reset_password!(new_password)
    update(
      password: new_password,
      reset_password_token: nil
    )
  end
end

# Controller
class PasswordResetsController < ApplicationController
  def create
    user = User.find_by(email: params[:email])
    user&.reset_password_token!
    # Send email with reset link
  end
  
  def edit
    @user = User.find_by(reset_password_token: params[:token])
    render :edit if @user
  end
  
  def update
    @user = User.find_by(reset_password_token: params[:token])
    
    if @user&.reset_password_token_valid?
      @user.reset_password!(params[:password])
      redirect_to login_path, notice: 'Password reset!'
    else
      render :edit, alert: 'Link expired'
    end
  end
end
```

## Multi-Tenant Authentication

```ruby
# app/models/user.rb
class User < ApplicationRecord
  has_many :accounts
  
  # Set current user for request
  def self.current=(user)
    @current_user = user
  end
  
  def self.current
    @current_user
  end
end

# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :set_current_user
  
  private
  
  def set_current_user
    User.current = current_user
  end
end
```

## Hands-On Exercise: Secure Blog

### Requirements
1. Implement user authentication:
   - User registration
   - Login/logout
   - Current user in views

2. Add authorization:
   - Users can only edit their own posts
   - Admins can edit any post
   - Only logged-in users can create posts

3. Add password reset:
   - Send reset email
   - Update password via link

### Starter Template

```ruby
# Gemfile
gem 'devise'
gem 'pundit'

# Generate models
rails generate devise User role:integer
rails generate model Post title:string content:text user:references
rails db:migrate
```

## Next Steps

- Implement two-factor authentication (2FA)
- Add OAuth integration (GitHub, Google login)
- Study JWT for API authentication
- Explore API token authentication

