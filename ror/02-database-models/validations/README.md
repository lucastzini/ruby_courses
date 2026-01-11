# Database Validations and Advanced Queries

## Objective
Master model validations and complex database query patterns.

## Custom Validations

### Validator Classes
```ruby
# app/validators/email_format_validator.rb
class EmailFormatValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if value.blank?
    
    unless value.match?(/\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i)
      record.errors.add(attribute, (options[:message] || 'is not a valid email'))
    end
  end
end

# Usage in model
class User < ApplicationRecord
  validates :email, email_format: true
end
```

### Conditional Validations
```ruby
class User < ApplicationRecord
  # Validate only if condition is true
  validates :phone, presence: true, if: -> { contact_method == 'phone' }
  validates :phone, presence: true, if: :phone_required?
  validates :email, presence: true, unless: :admin?
  
  private
  
  def phone_required?
    contact_method.present? && contact_method == 'phone'
  end
end
```

## Advanced Query Patterns

### Complex Where Conditions
```ruby
# Multiple conditions
users = User.where(role: 'admin', active: true)

# OR conditions
users = User.where('role = ? OR role = ?', 'admin', 'moderator')

# NOT conditions
users = User.where.not(role: 'guest')

# IN clause
users = User.where(id: [1, 2, 3])

# LIKE queries
users = User.where('email ILIKE ?', '%@gmail.com')

# Range queries
posts = Post.where(created_at: 1.week.ago..Time.current)

# Date comparisons
posts = Post.where('published_at > ?', 1.month.ago)
```

### Ordering and Grouping
```ruby
# Order by multiple columns
users = User.order(last_name: :asc, first_name: :asc)

# Order with nulls last
posts = Post.order('published_at DESC NULLS LAST')

# Group by
posts_by_author = Post.group(:user_id).count

# Group with having
active_authors = User
  .joins(:posts)
  .group('users.id')
  .having('COUNT(posts.id) > 5')

# Distinct
unique_authors = Post.select(:user_id).distinct
```

### Aggregation
```ruby
# Count
Post.count                           # Total posts
Post.where(published: true).count    # Published only

# Sum
total_views = Post.sum(:views)

# Average
avg_rating = Post.average(:rating)

# Min/Max
oldest_post = Post.minimum(:created_at)
newest_post = Post.maximum(:created_at)
```

### Subqueries
```ruby
# Subquery in where
popular_posts = Post.where('views > ?', Post.average(:views))

# Using where with model
posts_by_admin = Post.where(user_id: User.where(role: 'admin'))

# Exists check
users_with_posts = User.where('EXISTS (SELECT 1 FROM posts WHERE posts.user_id = users.id)')
```

## Scopes

```ruby
class Post < ApplicationRecord
  # Simple scope
  scope :published, -> { where(published: true) }
  scope :recent, -> { order(created_at: :desc) }
  scope :featured, -> { where(featured: true) }
  
  # Scope with parameters
  scope :by_author, ->(user_id) { where(user_id: user_id) }
  scope :created_since, ->(date) { where('created_at >= ?', date) }
  scope :with_min_views, ->(count) { where('views >= ?', count) }
  
  # Scope that returns boolean
  scope :very_popular, -> { where('views > 10000') }
  
  # Chainable scopes
  # Post.published.recent.featured
  # Post.recent.by_author(1).with_min_views(100)
end

# Custom scope method
class Post < ApplicationRecord
  def self.by_date_range(start_date, end_date)
    where(created_at: start_date..end_date)
  end
  
  # Usage
  Post.by_date_range(1.month.ago, Time.current)
end
```

## Association Queries

```ruby
class User < ApplicationRecord
  has_many :posts
  has_many :comments
end

# Get associated records
user = User.find(1)
user.posts              # All posts by user
user.posts.count       # Number of posts
user.posts.recent      # Chaining scopes

# Get specific associated records
user.posts.where(published: true)
user.posts.order(:title)

# Create through association
user.posts.create(title: 'New', content: 'Text')
user.posts.build(title: 'Draft')

# Reverse query
post = Post.find(1)
post.user              # Get the author

# Query through associations
comments_by_user = Comment.where(user_id: user.id)
posts_by_user = Post.where(user_id: user.id)
```

## Hands-On Exercise: Blog Query Builder

### Requirements
1. Create a Post model with:
   - title (string)
   - content (text)
   - views (integer)
   - published (boolean)
   - published_at (datetime)
   - user_id (foreign key)

2. Create custom validations:
   - Title must be unique
   - Content must be at least 10 characters
   - Published date must be in the past

3. Create scopes:
   - published
   - recent
   - popular (views > 100)
   - by_author(user_id)

4. Write queries in Rails console:
   - Find all published posts
   - Find posts created this month
   - Find most viewed post
   - Count posts by author
   - Find authors with most posts

## Next Steps

- Learn about callbacks for automatic actions
- Master eager loading to prevent N+1 queries
- Explore database indexes for optimization
- Move to testing patterns

