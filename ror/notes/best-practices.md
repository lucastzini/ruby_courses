# Rails Best Practices and Conventions

## Naming Conventions

### Models
```ruby
# Singular, CamelCase
class Post < ApplicationRecord
end

class Comment < ApplicationRecord
end
```

### Controllers
```ruby
# Plural, CamelCase with 'Controller' suffix
class PostsController < ApplicationController
end

class CommentsController < ApplicationController
end
```

### Database Tables
```ruby
# Plural, snake_case
posts
comments
user_posts
```

### Database Columns
```ruby
# snake_case
first_name
email_address
published_at
```

### Foreign Keys
```ruby
# singular_id
user_id
post_id
category_id
```

### Routes
```ruby
# Plural, snake_case paths
/posts
/users
/admin/dashboard
```

## File Organization

```
app/
├── controllers/
│   ├── posts_controller.rb
│   ├── comments_controller.rb
│   └── admin/
│       └── users_controller.rb
├── models/
│   ├── post.rb
│   ├── comment.rb
│   └── user.rb
├── views/
│   ├── posts/
│   │   ├── index.html.erb
│   │   ├── show.html.erb
│   │   ├── _form.html.erb
│   │   └── _post_card.html.erb
│   ├── shared/
│   │   ├── _navbar.html.erb
│   │   └── _footer.html.erb
│   └── layouts/
│       └── application.html.erb
└── mailers/
    └── user_mailer.rb
```

## Code Organization Best Practices

### Skinny Controllers, Fat Models
```ruby
# Bad - Too much logic in controller
class PostsController < ApplicationController
  def create
    @post = Post.new(post_params)
    @post.title = @post.title.capitalize
    @post.slug = @post.title.downcase.gsub(' ', '-')
    @post.excerpt = @post.content[0...100]
    if @post.save
      # Send emails, update cache, etc.
    end
  end
end

# Good - Logic in model
class Post < ApplicationRecord
  before_save :prepare_post
  
  private
  
  def prepare_post
    self.title = title.capitalize if title.present?
    self.slug = generate_slug
    self.excerpt = content[0...100] if content.present?
  end
  
  def generate_slug
    title.downcase.gsub(' ', '-')
  end
end

class PostsController < ApplicationController
  def create
    @post = Post.new(post_params)
    @post.save
  end
end
```

### Service Objects for Complex Logic
```ruby
# app/services/publish_post_service.rb
class PublishPostService
  def initialize(post)
    @post = post
  end
  
  def call
    validate_post
    @post.update(published: true, published_at: Time.current)
    send_notification
    update_search_index
  end
  
  private
  
  def validate_post
    raise 'Post must have title' unless @post.title.present?
  end
  
  def send_notification
    # Send email to followers
  end
  
  def update_search_index
    # Update Elasticsearch
  end
end

# In controller
def publish
  service = PublishPostService.new(@post)
  if service.call
    redirect_to @post, notice: 'Published'
  end
end
```

### Concerns for Shared Behavior
```ruby
# app/models/concerns/timestampable.rb
module Timestampable
  extend ActiveSupport::Concern
  
  included do
    scope :recent, -> { order(created_at: :desc) }
  end
  
  def recent?
    created_at > 1.week.ago
  end
end

# app/models/post.rb
class Post < ApplicationRecord
  include Timestampable
end
```

## Testing Best Practices

```ruby
# spec/models/post_spec.rb
require 'rails_helper'

describe Post do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:content) }
    it { is_expected.to validate_uniqueness_of(:slug) }
  end
  
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:comments) }
  end
  
  describe '#generate_slug' do
    it 'creates slug from title' do
      post = build(:post, title: 'Test Post')
      expect(post.slug).to eq('test-post')
    end
  end
  
  describe '.recent' do
    it 'returns posts ordered by creation date' do
      old_post = create(:post, created_at: 2.days.ago)
      new_post = create(:post)
      expect(Post.recent).to eq([new_post, old_post])
    end
  end
end

# spec/controllers/posts_controller_spec.rb
describe PostsController do
  let(:user) { create(:user) }
  let(:post) { create(:post, user: user) }
  
  describe 'GET show' do
    it 'assigns post' do
      get :show, params: { id: post.slug }
      expect(assigns(:post)).to eq(post)
    end
    
    it 'renders show template' do
      get :show, params: { id: post.slug }
      expect(response).to render_template :show
    end
  end
  
  describe 'POST create' do
    context 'with valid params' do
      let(:valid_params) { attributes_for(:post) }
      
      it 'creates a post' do
        sign_in user
        expect {
          post :create, params: { post: valid_params }
        }.to change(Post, :count).by(1)
      end
    end
  end
end
```

## Security Best Practices

### Strong Parameters
```ruby
# Always whitelist params
def post_params
  params.require(:post).permit(:title, :content, tag_ids: [])
end

# Never do this
def post_params
  params.require(:post).permit!  # Allows all params
end
```

### SQL Injection Prevention
```ruby
# Bad - vulnerable to SQL injection
Post.where("title = '#{title}'")

# Good - use parameterized queries
Post.where(title: title)
Post.where('title = ?', title)
Post.where('title ILIKE ?', "%#{query}%")
```

### XSS Prevention
```erb
<!-- Good - automatically escapes -->
<%= @post.title %>

<!-- Bad - only if you really trust the content -->
<%= raw @post.content %>
```

### CSRF Protection
```erb
<!-- Automatically included in forms -->
<%= form_with(model: @post) do |f| %>
  <!-- CSRF token automatically added -->
<% end %>
```

### Rate Limiting
```ruby
class API::PostsController < ApplicationController
  before_action :check_rate_limit
  
  private
  
  def check_rate_limit
    key = "api_#{request.remote_ip}"
    count = Rails.cache.read(key) || 0
    
    if count > 100  # 100 requests per minute
      render json: { error: 'Rate limited' }, status: :too_many_requests
    else
      Rails.cache.write(key, count + 1, expires_in: 1.minute)
    end
  end
end
```

## Performance Best Practices

### N+1 Query Prevention
```ruby
# Bad - causes N+1 query
@posts = Post.all
@posts.each do |post|
  puts post.user.name  # N queries
end

# Good - eager load associations
@posts = Post.includes(:user)
@posts.each do |post|
  puts post.user.name  # 1 query
end

# For nested associations
@posts = Post.includes(:user, :comments)
```

### Caching
```ruby
# Fragment caching
<% cache @post do %>
  <%= @post.title %>
  <%= @post.content %>
<% end %>

# Key-based caching
<% cache "post-#{@post.cache_key}" do %>
  <!-- content -->
<% end %>

# Cache query results
def top_posts
  Rails.cache.fetch('top_posts', expires_in: 1.hour) do
    Post.published.order(views: :desc).limit(10)
  end
end
```

### Background Jobs
```ruby
class SendPostNotificationJob < ApplicationJob
  queue_as :default
  
  def perform(post_id)
    post = Post.find(post_id)
    User.find_each do |user|
      PostMailer.new_post(post, user).deliver_later
    end
  end
end

# In controller
SendPostNotificationJob.perform_later(@post.id)
```

## Code Quality

### Method Size
```ruby
# Keep methods small and focused
# Ideal: 5-10 lines
# Maximum: 20 lines

# Break long methods into smaller ones
def process_post
  validate_post
  update_post
  send_notifications
  update_cache
end
```

### Indentation and Formatting
```ruby
# Use 2-space indentation
def create
  @post = Post.new(post_params)
  if @post.save
    redirect_to @post
  else
    render :new
  end
end
```

### Comments
```ruby
# Good - explains WHY, not WHAT
def generate_slug
  # Use parameterize for URL-friendly slugs
  self.slug = title.parameterize
end

# Bad - explains obvious
def title
  # Returns the title
  @title
end
```

### Variable Naming
```ruby
# Good - clear, descriptive names
user = current_user
published_posts = Post.published

# Bad - unclear abbreviations
usr = current_user
pp = Post.published
tmp = data
```

## Error Handling

```ruby
# Good error handling
class PostsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  
  def show
    @post = Post.find(params[:id])
  end
  
  private
  
  def handle_not_found
    render json: { error: 'Post not found' }, status: :not_found
  end
end
```

## Documentation

```ruby
# Good class documentation
class PublishPostService
  # Service to publish a post and notify followers
  #
  # Example:
  #   service = PublishPostService.new(post)
  #   service.call
  #
  def initialize(post)
    @post = post
  end
  
  # Publish the post and send notifications
  #
  # Returns true if successful, false otherwise
  def call
    # implementation
  end
end
```

## Common Anti-Patterns to Avoid

1. **God Objects** - Classes that do too much
2. **Deep Nesting** - Deeply nested conditionals
3. **Magic Numbers** - Unexplained numbers in code
4. **Global Variables** - Shared mutable state
5. **Copy-Paste Code** - Duplicate code instead of extraction
6. **Over-Engineering** - Complex solutions to simple problems
7. **Ignoring Errors** - Silent failures
8. **Tight Coupling** - Hard dependencies between classes

