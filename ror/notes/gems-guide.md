# Popular Rails Gems Guide

Essential gems and libraries for Rails development.

## Authentication & Authorization

### Devise
User authentication with built-in features.
```ruby
gem 'devise'

# Features: Registration, login, password reset, email confirmation
# Use when: You need user authentication
```

### Pundit
Authorization framework for role-based access control.
```ruby
gem 'pundit'

# Example:
# authorize @post  # Check if user can access post
```

### CanCanCan
Ability-based authorization.
```ruby
gem 'cancancan'

# Define abilities in app/models/ability.rb
```

## Forms & Validation

### SimpleForm
Simplified form helpers.
```ruby
gem 'simple_form'

<%= simple_form_for @post do |f| %>
  <%= f.input :title %>
  <%= f.input :content, as: :text %>
<% end %>
```

### ActiveRecord Enum
Type-safe enums for models.
```ruby
class Post < ApplicationRecord
  enum status: { draft: 0, published: 1, archived: 2 }
end

post.draft?         # Check status
post.published!     # Update status
Post.published      # Scope for published posts
```

## Pagination

### Pagy
Fast and lightweight pagination.
```ruby
gem 'pagy'

@pagy, @posts = pagy(Post.all)
<%= pagy_nav(@pagy) %>
```

### Kaminari
Popular pagination library.
```ruby
gem 'kaminari'

@posts = Post.page(params[:page])
<%= paginate @posts %>
```

## Search

### Ransack
Object-oriented search for models.
```ruby
gem 'ransack'

@q = Post.ransack(params[:q])
@posts = @q.result

<%= search_form_for @q do |f| %>
  <%= f.text_field :title_cont, placeholder: 'Title' %>
  <%= f.submit 'Search' %>
<% end %>
```

### Elasticsearch-Rails
Full-text search with Elasticsearch.
```ruby
gem 'elasticsearch-rails'

# For advanced search capabilities
```

## File Upload

### AWS S3
Cloud storage integration.
```ruby
gem 'aws-sdk-s3'

class User < ApplicationRecord
  has_one_attached :avatar
end
```

### ImageProcessing
Image manipulation.
```ruby
gem 'image_processing'

# Process images during upload
variant = image.variant(resize: "200x200")
```

## Background Jobs

### Sidekiq
Fast background job processor.
```ruby
gem 'sidekiq'

class SendEmailJob < ApplicationJob
  queue_as :default
  
  def perform(user_id)
    user = User.find(user_id)
    UserMailer.welcome(user).deliver_now
  end
end

# Enqueue job
SendEmailJob.perform_later(user.id)
```

### DelayedJob
Database-backed background jobs.
```ruby
gem 'delayed_job_active_record'

# Simple inline jobs
@post.delay.process
```

## Caching

### Redis
In-memory data store for caching.
```ruby
gem 'redis'

# Use for caching, sessions, real-time features
Rails.cache.write('key', value, expires_in: 1.hour)
Rails.cache.read('key')
```

## Testing

### RSpec
Behavior-driven testing framework.
```ruby
gem 'rspec-rails'

describe Post do
  it { is_expected.to validate_presence_of(:title) }
end
```

### FactoryBot
Fixture replacement for creating test data.
```ruby
gem 'factory_bot'

FactoryBot.define do
  factory :post do
    title { 'Test Post' }
    content { 'Content' }
  end
end

create(:post)
```

### Faker
Generate realistic test data.
```ruby
gem 'faker'

Faker::Name.name
Faker::Internet.email
Faker::Lorem.paragraph
```

### Capybara
Integration testing for web applications.
```ruby
gem 'capybara'

describe 'User can view posts' do
  it 'shows post title' do
    post = create(:post, title: 'Test')
    visit posts_path
    expect(page).to have_content('Test')
  end
end
```

## Code Quality

### RuboCop
Static code analyzer for Ruby style.
```ruby
gem 'rubocop'

# Run: rubocop
```

### Brakeman
Security vulnerability scanner.
```ruby
gem 'brakeman'

# Run: brakeman
```

### Bullet
Detect N+1 queries.
```ruby
gem 'bullet'

# Shows N+1 query warnings in development
```

## API Development

### FastJSON API
Fast JSON API serializer.
```ruby
gem 'fast_jsonapi'

class PostSerializer
  include FastJsonapi::ObjectSerializer
  attributes :title, :content
end
```

### JSONAPI Serializer
Serialize models to JSON:API spec.
```ruby
gem 'jsonapi-serializer'

class PostSerializer
  include JSONAPI::Serializer
  attributes :title, :content
end
```

### GraphQL
Query language for APIs.
```ruby
gem 'graphql'

# For complex API requirements
```

## Monitoring & Logging

### Sentry
Error tracking and monitoring.
```ruby
gem 'sentry-rails'

# Automatic error reporting to Sentry
```

### Lograge
Structured logging for Rails.
```ruby
gem 'lograge'

# Cleaner, JSON-formatted logs
```

## Admin Panels

### ActiveAdmin
Ready-made admin interface.
```ruby
gem 'activeadmin'

# Automatic CRUD interface for models
```

### Administrate
Customizable admin dashboard.
```ruby
gem 'administrate'

# More flexible than ActiveAdmin
```

## SEO

### FriendlyId
SEO-friendly slugs.
```ruby
gem 'friendly_id'

class Post < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: :slugged
end

post = Post.find('my-post-title')
```

## Real-time Features

### ActionCable
WebSocket framework (built-in).
```ruby
# Built into Rails for real-time updates
```

### Hotwire Turbo
Modern navigation and forms without JavaScript.
```ruby
# Built into modern Rails apps
```

## Internationalization

### I18n
Multi-language support (built-in).
```ruby
# config/locales/en.yml
hello: 'Hello'

t('hello')  # Get translation
```

## Commonly Used Gem Bundles

### Typical Gemfile

```ruby
source 'https://rubygems.org'

gem 'rails', '~> 7.0'
gem 'sqlite3', '~> 1.4'
gem 'puma', '~> 5.0'

# Frontend
gem 'sass-rails', '>= 6'
gem 'webpacker', '~> 5.0'
gem 'turbolinks-rails'
gem 'jbuilder', '~> 2.7'

# Authentication
gem 'devise'
gem 'pundit'

# Forms
gem 'simple_form'

# Pagination
gem 'pagy'

# Search
gem 'ransack'

# File uploads
gem 'aws-sdk-s3'

# Jobs
gem 'sidekiq'

# Caching
gem 'redis'

group :development, :test do
  gem 'byebug', platforms: [:mri, :mingw, :x64_mingw]
  gem 'rspec-rails'
  gem 'factory_bot_rails'
  gem 'faker'
end

group :development do
  gem 'rubocop'
  gem 'bullet'
end

group :test do
  gem 'capybara'
end
```

## Gem Selection Tips

1. **Check Popularity**: Use gems with active maintainers
2. **Read Reviews**: Check GitHub stars and recent activity
3. **Test First**: Use in small project before large ones
4. **Alternative Options**: Know alternatives for critical gems
5. **Keep Updated**: Regularly update gems for security
6. **Minimal Dependencies**: Avoid adding gems for small tasks
7. **Documentation**: Choose gems with good documentation

## Useful Websites

- [Ruby Gems](https://rubygems.org) - Official gem repository
- [GitHub](https://github.com) - Source code and issues
- [Awesome Ruby](https://awesome-ruby.com) - Curated gem lists

