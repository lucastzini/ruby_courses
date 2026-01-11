# Database Models - Scopes & Queries - Exercises
# Master advanced querying and ActiveRecord scopes

class ScopesExercise1
  def self.basic_scopes
    <<~RUBY
      class Post < ApplicationRecord
        scope :published, -> { where(published: true) }
        scope :recent, -> { order(created_at: :desc) }
        scope :by_user, ->(user_id) { where(user_id: user_id) }
        scope :popular, -> { where('views > ?', 100) }
        scope :this_month, -> { where(created_at: Time.current.beginning_of_month..) }

        def self.search(query)
          where("title LIKE ? OR content LIKE ?", "%#{query}%", "%#{query}%")
        end

        def self.featured
          published.popular.recent
        end
      end

      # Usage:
      Post.published                    # Only published posts
      Post.recent                       # Ordered by newest
      Post.published.recent             # Chained
      Post.by_user(1)                   # Posts by user 1
      Post.search('ruby')               # Search posts
      Post.featured                     # Featured posts
    RUBY
  end

  def self.default_scope
    <<~RUBY
      class Post < ApplicationRecord
        default_scope { order(created_at: :desc) }

        # Disable default scope
        Post.unscoped.all
      end

      # Be careful with default_scope!
      # Better: use explicit scopes instead
    RUBY
  end

  def self.named_scopes
    <<~RUBY
      class Post < ApplicationRecord
        scope :active, -> { where(archived: false) }
        scope :inactive, -> { where(archived: true) }
        scope :for_timeline, -> { active.published.recent }
      end

      # Usage:
      posts = Post.for_timeline
      # Same as: Post.active.published.recent
    RUBY
  end
end

class ScopesExercise2
  def self.complex_queries
    <<~RUBY
      class Post < ApplicationRecord
        has_many :comments
      end

      # Count posts per user
      Post.group(:user_id).count
      # => { 1 => 5, 2 => 3, 3 => 8 }

      # Posts with at least 5 comments
      Post.joins(:comments)
          .group('posts.id')
          .having('COUNT(comments.id) >= ?', 5)

      # Subquery
      Post.where(id: Comment.select(:post_id).distinct)

      # CASE statement
      Post.select('posts.*', 'CASE WHEN views > 100 THEN \'popular\' ELSE \'new\' END AS popularity')
    RUBY
  end

  def self.eager_loading
    <<~RUBY
      # N+1 query problem - BAD
      posts = Post.all
      posts.each do |post|
        puts post.user.name  # Separate query for each post
      end

      # GOOD - Use includes
      posts = Post.includes(:user)
      posts.each do |post|
        puts post.user.name  # Already loaded
      end

      # Or use joins for filtering
      posts = Post.joins(:user)
                  .where(users: { active: true })

      # Multiple associations
      posts = Post.includes(:user, :comments)
      posts = Post.includes(user: :profile, comments: :author)
    RUBY
  end

  def self.pluck_and_pick
    <<~RUBY
      # Get just one column - fast!
      Post.pluck(:id, :title)
      # => [
      #   [1, 'First Post'],
      #   [2, 'Second Post']
      # ]

      # Get IDs only
      Post.where(published: true).pluck(:id)

      # Pick from loaded records
      posts = Post.published
      posts.map(&:title)  # Already loaded, no query
    RUBY
  end
end

class ScopesExercise3
  def self.ordering_and_pagination
    <<~RUBY
      class Post < ApplicationRecord
        scope :recent, -> { order(created_at: :desc) }
        scope :by_title, -> { order(title: :asc) }
        scope :most_viewed, -> { order(views: :desc) }
      end

      # Pagination with will_paginate gem
      posts = Post.paginate(page: 1, per_page: 10)

      # Or with kaminari gem
      posts = Post.page(params[:page]).per(10)

      # Limit and offset
      Post.limit(10).offset(20)

      # First, last
      Post.first
      Post.last
      Post.first(5)
    RUBY
  end

  def self.distinct_and_uniq
    <<~RUBY
      # SELECT DISTINCT
      Post.joins(:comments).distinct
      # Prevents duplicate posts if multiple comments

      # In memory (use after loading)
      posts = Post.all.to_a.uniq { |p| p.user_id }
    RUBY
  end
end

class ScopesExercise4
  def self.calculated_fields
    <<~RUBY
      class User < ApplicationRecord
        has_many :posts

        def post_count
          posts.count
        end

        def recent_post
          posts.recent.first
        end
      end

      # Better: Use counter cache
      class User < ApplicationRecord
        has_many :posts, counter_cache: true
      end

      class Post < ApplicationRecord
        belongs_to :user

        def self.create_table_migration
          # Add posts_count column to users
          add_column :users, :posts_count, :integer, default: 0
        end
      end

      # Then access quickly
      user.posts_count  # From database, not counted
    RUBY
  end

  def self.aggregate_queries
    <<~RUBY
      # Sum, Average, Min, Max
      Post.sum(:views)
      Post.average(:rating)
      Post.minimum(:created_at)
      Post.maximum(:views)

      # With group
      Post.group(:user_id).sum(:views)
      # => { 1 => 500, 2 => 300 }

      # Count distinct
      Post.select('COUNT(DISTINCT user_id)').first.count
    RUBY
  end
end

# Solution Functions
def solution_scopes
  puts ScopesExercise1.basic_scopes
end

def solution_complex_queries
  puts ScopesExercise2.complex_queries
end

def solution_eager_loading
  puts ScopesExercise2.eager_loading
end

if __FILE__ == $0
  puts "===== SCOPES & QUERIES EXERCISES ====="
  solution_scopes
end
