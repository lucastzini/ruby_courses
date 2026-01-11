# Database Models and Associations

## Objective
Master ActiveRecord models, database design, and relationships between models.

## Creating Models

### Generate a Model
```bash
# Create a model with attributes
rails generate model User name:string email:string age:integer

# This creates:
# - app/models/user.rb
# - db/migrate/[timestamp]_create_users.rb

# Run the migration
rails db:migrate
```

### Model Definition

```ruby
# app/models/user.rb
class User < ApplicationRecord
  # Associations (relationships with other models)
  has_many :posts, dependent: :destroy
  has_one :profile
  
  # Validations
  validates :name, presence: true
  validates :email, uniqueness: true
  
  # Callbacks
  before_save :normalize_email
  after_create :create_profile
  
  # Scopes
  scope :active, -> { where(active: true) }
  scope :created_after, ->(date) { where('created_at > ?', date) }
  
  private
  
  def normalize_email
    self.email = email.downcase.strip
  end
  
  def create_profile
    Profile.create(user: self)
  end
end
```

## Associations (Relationships)

### One-to-Many: has_many and belongs_to

```ruby
# app/models/author.rb
class Author < ApplicationRecord
  has_many :books, dependent: :destroy
end

# app/models/book.rb
class Book < ApplicationRecord
  belongs_to :author
end
```

**Database migration:**
```ruby
# Create books table with author_id
class CreateBooks < ActiveRecord::Migration[7.0]
  def change
    create_table :books do |t|
      t.string :title
      t.references :author, foreign_key: true  # Creates author_id column
      t.timestamps
    end
  end
end
```

**Usage:**
```ruby
author = Author.find(1)
author.books              # All books by this author
author.books.create(title: 'New Book')
author.books.build(title: 'Draft')  # Not saved yet

book = Book.find(1)
book.author              # The author of this book
book.author_id = 2
book.save
```

### One-to-One: has_one and belongs_to

```ruby
# app/models/user.rb
class User < ApplicationRecord
  has_one :profile
end

# app/models/profile.rb
class Profile < ApplicationRecord
  belongs_to :user
end
```

**Database migration:**
```ruby
create_table :profiles do |t|
  t.references :user, foreign_key: true
  t.string :bio
  t.timestamps
end
```

**Usage:**
```ruby
user = User.find(1)
user.profile              # Get the profile
user.build_profile(bio: 'Hi')
user.create_profile(bio: 'Hello')

profile = Profile.find(1)
profile.user             # Get the user
profile.user_id = 2
```

### Many-to-Many: has_many :through

```ruby
# app/models/student.rb
class Student < ApplicationRecord
  has_many :enrollments
  has_many :courses, through: :enrollments
end

# app/models/course.rb
class Course < ApplicationRecord
  has_many :enrollments
  has_many :students, through: :enrollments
end

# app/models/enrollment.rb
class Enrollment < ApplicationRecord
  belongs_to :student
  belongs_to :course
end
```

**Database migration:**
```ruby
class CreateEnrollments < ActiveRecord::Migration[7.0]
  def change
    create_table :enrollments do |t|
      t.references :student, foreign_key: true
      t.references :course, foreign_key: true
      t.string :grade
      t.timestamps
    end
  end
end
```

**Usage:**
```ruby
student = Student.find(1)
student.courses              # All courses for this student
student.courses.create(name: 'Rails 101')

course = Course.find(1)
course.students             # All students in this course

# Add existing relationship
student.courses << course
student.enrollments         # Access the join model
```

### Polymorphic Associations

```ruby
# app/models/comment.rb
class Comment < ApplicationRecord
  belongs_to :commentable, polymorphic: true
end

# app/models/post.rb
class Post < ApplicationRecord
  has_many :comments, as: :commentable
end

# app/models/photo.rb
class Photo < ApplicationRecord
  has_many :comments, as: :commentable
end
```

**Database migration:**
```ruby
create_table :comments do |t|
  t.string :content
  t.references :commentable, polymorphic: true
  t.timestamps
end
```

**Usage:**
```ruby
post = Post.find(1)
post.comments.create(content: 'Nice post!')

photo = Photo.find(1)
photo.comments.create(content: 'Great photo!')

comment = Comment.find(1)
comment.commentable       # Returns the post or photo
```

## Validations

```ruby
class User < ApplicationRecord
  # Presence validation
  validates :name, presence: true
  
  # Length validation
  validates :password, length: { minimum: 8, maximum: 20 }
  
  # Format/regex validation
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  
  # Uniqueness validation
  validates :username, uniqueness: true
  validates :email, uniqueness: { case_sensitive: false }
  
  # Inclusion validation
  validates :role, inclusion: { in: ['admin', 'user', 'moderator'] }
  
  # Numericality
  validates :age, numericality: { greater_than_or_equal_to: 18 }
  
  # Multiple validations on one attribute
  validates :email,
    presence: true,
    uniqueness: true,
    format: { with: URI::MailTo::EMAIL_REGEXP }
  
  # Custom validation
  validates :start_date, :end_date, presence: true
  validate :end_date_after_start_date
  
  private
  
  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?
    
    if end_date < start_date
      errors.add(:end_date, 'must be after start date')
    end
  end
end
```

## Scopes

```ruby
class Post < ApplicationRecord
  # Simple scope
  scope :published, -> { where(published: true) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Scope with parameters
  scope :by_author, ->(author) { where(author: author) }
  scope :created_after, ->(date) { where('created_at > ?', date) }
  
  # Chaining scopes
  # Post.published.recent.by_author('John')
end
```

**Usage:**
```ruby
Post.published              # All published posts
Post.recent                 # Posts ordered by creation
Post.published.recent       # Combining scopes
Post.by_author('John')      # With parameters
```

## Callbacks

```ruby
class User < ApplicationRecord
  # Before validations
  before_validation :normalize_email
  
  # Before save (before create or update)
  before_save :encrypt_password
  
  # After save (after create or update)
  after_save :send_notification
  
  # After create
  after_create :create_default_profile
  
  # After update
  after_update :clear_cache
  
  # After destroy
  after_destroy :cleanup_files
  
  private
  
  def normalize_email
    self.email = email.downcase.strip if email
  end
end
```

## Queries

```ruby
# Find by ID
user = User.find(1)

# Find or raise error
user = User.find_by!(email: 'test@example.com')

# Find with condition
user = User.find_by(email: 'test@example.com')

# Find all
users = User.all

# Where conditions
users = User.where(role: 'admin')
users = User.where('age > ?', 18)
users = User.where('email LIKE ?', '%@example.com')

# Multiple conditions
users = User.where(role: 'admin', active: true)

# Order
users = User.order(:name)
users = User.order(created_at: :desc)

# Limit and offset
users = User.limit(10)
users = User.limit(10).offset(20)  # Pagination

# Select specific columns
users = User.select(:id, :name)

# Distinct
users = User.distinct.select(:role)

# Count, sum, average
User.count
User.where(role: 'admin').count
Post.sum(:views)
Post.average(:rating)

# Includes (eager loading - prevents N+1)
posts = Post.includes(:author, :comments)

# Chain queries
users = User
  .where(active: true)
  .order(created_at: :desc)
  .limit(10)
```

## Hands-On Exercise: Blog Application

### Step 1: Create Models
```bash
rails generate model User name:string email:string
rails generate model Post title:string content:text user:references
rails generate model Comment content:text post:references user:references
rails db:migrate
```

### Step 2: Set Up Associations
```ruby
# app/models/user.rb
class User < ApplicationRecord
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
end

# app/models/post.rb
class Post < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  validates :title, :content, presence: true
end

# app/models/comment.rb
class Comment < ApplicationRecord
  belongs_to :post
  belongs_to :user
  validates :content, presence: true
end
```

### Step 3: Test in Rails Console
```bash
rails console

# Create a user
user = User.create(name: 'John', email: 'john@example.com')

# Create posts
post = user.posts.create(title: 'First Post', content: 'Content here')

# Create comments
comment = post.comments.create(content: 'Great post!', user: user)

# Query data
Post.includes(:user, :comments)
User.where(active: true)
```

## Next Steps

- Add more complex validations
- Practice various query patterns
- Implement callbacks for business logic
- Learn about database optimization
- Move to authentication exercises

