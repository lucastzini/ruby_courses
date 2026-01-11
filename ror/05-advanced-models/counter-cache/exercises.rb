# Advanced Models - Counter Cache - Exercises
# Optimize counts with automatic counter caching

class CounterCacheExercise1
  def self.basic_counter_cache
    <<~RUBY
      # Database setup
      class CreateUsers < ActiveRecord::Migration[6.0]
        def change
          create_table :users do |t|
            t.string :name
            t.integer :posts_count, default: 0
            t.timestamps
          end
        end
      end

      # Models
      class User < ApplicationRecord
        has_many :posts, dependent: :destroy
      end

      class Post < ApplicationRecord
        belongs_to :user, counter_cache: true
      end

      # Usage
      user = User.first
      user.posts_count  # Reads from database, super fast
      # Instead of: user.posts.count (which counts every time)

      # Auto-increments on post creation
      post = user.posts.create(title: "New Post")
      user.reload.posts_count  # 1

      # Auto-decrements on post destruction
      post.destroy
      user.reload.posts_count  # 0
    RUBY
  end

  def self.counter_cache_with_conditions
    <<~RUBY
      # Database
      add_column :users, :published_posts_count, :integer, default: 0

      # Model with counter_cache
      class Post < ApplicationRecord
        belongs_to :user, counter_cache: :published_posts_count,
                           counter_cache: { published_posts_count: :published? }
      end

      class User < ApplicationRecord
        has_many :posts, dependent: :destroy

        def published_posts
          posts.where(published: true)
        end
      end

      # Alternative: Custom counter cache
      class Post < ApplicationRecord
        belongs_to :user
        after_save { update_counters }
        after_destroy { update_counters }

        private

        def update_counters
          if user
            published_count = user.posts.where(published: true).count
            user.update_column(:published_posts_count, published_count)
          end
        end
      end
    RUBY
  end
end

class CounterCacheExercise2
  def self.has_many_through_counter_cache
    <<~RUBY
      # Models
      class User < ApplicationRecord
        has_many :posts, dependent: :destroy
        has_many :comments, through: :posts

        # Manual counter_cache for through association
        def update_comments_count
          self.comments_count = comments.count
          save
        end
      end

      class Post < ApplicationRecord
        belongs_to :user, counter_cache: true
        has_many :comments, dependent: :destroy
      end

      class Comment < ApplicationRecord
        belongs_to :post, counter_cache: true
        belongs_to :user

        # Maintain both counters
        after_create :update_user_comments_count
        after_destroy :update_user_comments_count

        private

        def update_user_comments_count
          post.user.update_comments_count
        end
      end

      # Usage
      user.posts_count        # Via counter_cache
      user.comments.count     # Via association
      user.comments_count     # Manual counter
    RUBY
  end

  def self.polymorphic_counter_cache
    <<~RUBY
      # Polymorphic association with counter cache
      class User < ApplicationRecord
        has_many :likes, as: :likeable
      end

      class Post < ApplicationRecord
        has_many :likes, as: :likeable, dependent: :destroy
      end

      class Comment < ApplicationRecord
        has_many :likes, as: :likeable, dependent: :destroy
      end

      class Like < ApplicationRecord
        belongs_to :user
        belongs_to :likeable, polymorphic: true
      end

      # Manual counter cache for polymorphic
      class Like < ApplicationRecord
        belongs_to :user
        belongs_to :likeable, polymorphic: true

        after_create :increment_counter
        after_destroy :decrement_counter

        private

        def increment_counter
          likeable.increment!(:likes_count)
        end

        def decrement_counter
          likeable.decrement!(:likes_count)
        end
      end

      # Or use touch to update association's updated_at
      class Like < ApplicationRecord
        belongs_to :likeable, polymorphic: true, touch: true
      end
    RUBY
  end
end

class CounterCacheExercise3
  def self.reset_counter_cache
    <<~RUBY
      # Sometimes counter cache gets out of sync
      # Reset it programmatically

      # Single record
      User.reset_counters(user.id, :posts)
      Post.reset_counters(post.id, :comments)

      # All records
      User.find_each do |user|
        User.reset_counters(user.id, :posts, :comments)
      end

      # Rake task to fix all counters
      # lib/tasks/counters.rake
      namespace :counters do
        desc "Reset all counter caches"
        task reset_all: :environment do
          User.find_each do |user|
            User.reset_counters(user.id, :posts)
          end
          Post.find_each do |post|
            Post.reset_counters(post.id, :comments)
          end
        end
      end

      # Run: rake counters:reset_all
    RUBY
  end

  def self.counter_cache_performance
    <<~RUBY
      # WITHOUT counter_cache (SLOW)
      users = User.all
      users.each do |user|
        puts "#{user.name}: #{user.posts.count}"
      end
      # N + 1 queries! One COUNT for each user

      # WITH counter_cache (FAST)
      users = User.all
      users.each do |user|
        puts "#{user.name}: #{user.posts_count}"
      end
      # One query total! Values already loaded

      # If you really need counts with active query:
      # Use .size instead of .count on loaded associations
      post = Post.first
      post.comments.load.size  # Already loaded, uses array size
    RUBY
  end
end

# Solution Functions
def solution_basic_counter
  puts CounterCacheExercise1.basic_counter_cache
end

def solution_counter_performance
  puts CounterCacheExercise3.counter_cache_performance
end

if __FILE__ == $0
  puts "===== COUNTER CACHE EXERCISES ====="
  solution_basic_counter
end
