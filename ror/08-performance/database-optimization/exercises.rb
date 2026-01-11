# Performance - Database Optimization - Exercises
# Master optimizing database queries and schema

class DatabaseOptimizationExercise1
  def self.database_indexing
    <<~RUBY
      # Indexes speed up queries dramatically
      class CreatePosts < ActiveRecord::Migration[6.0]
        def change
          create_table :posts do |t|
            t.string :title, null: false
            t.text :body
            t.references :user, foreign_key: true
            t.datetime :published_at
            t.boolean :featured, default: false
            t.timestamps
          end

          # Add indexes
          add_index :posts, :user_id
          add_index :posts, :published_at
          add_index :posts, :featured
          add_index :posts, [:user_id, :published_at]  # Composite index
          add_index :posts, :title, using: :btree  # B-tree
          add_index :posts, :slug, unique: true  # Unique constraint
        end
      end

      # When to add indexes:
      # 1. Foreign keys (for joins)
      # 2. Frequently filtered columns (WHERE clauses)
      # 3. Sorted columns (ORDER BY)
      # 4. Composite indexes for common queries

      # Query patterns that benefit from indexes:
      Post.where(user_id: 1)           # Needs index on user_id
      Post.where(published: true)      # Needs index on published
      Post.where(user_id: 1, published: true)  # Composite index
      Post.order(:published_at)        # Needs index on published_at
    RUBY
  end

  def self.avoid_indexes
    <<~RUBY
      # Indexes have trade-offs
      # Pros: Faster reads
      # Cons: Slower writes, more storage

      # Don't index:
      # 1. Columns with low cardinality (too many duplicates)
      class User < ApplicationRecord
        # 'active' has only true/false - bad index
      end

      # 2. Columns that are rarely used
      # 3. Very large text columns
      # 4. Boolean columns (usually use partial index)

      # Partial index (more specific)
      add_index :posts, :user_id, where: "published = true"
      # Only index published posts

      # Full-text search index
      add_index :posts, :title, using: :gin
      # PostgreSQL full-text search
    RUBY
  end
end

class DatabaseOptimizationExercise2
  def self.query_optimization
    <<~RUBY
      # Bad query
      Post.where("created_at > ?", Time.current - 1.month).select(:id, :title)

      # Better
      Post.where(created_at: 1.month.ago..)
          .select(:id, :title)
          .order(created_at: :desc)
          .limit(10)

      # Use EXPLAIN to analyze
      Post.where(user_id: 1).explain
      # Output shows query plan and index usage

      # Bad: Using function on indexed column
      Post.where("YEAR(created_at) = 2024")
      # Better:
      Post.where(created_at: '2024-01-01'..'2024-12-31')

      # Bad: OR queries (slow)
      Post.where("user_id = ? OR user_id = ?", 1, 2)
      # Better:
      Post.where(user_id: [1, 2])

      # Bad: Subqueries (multiple queries)
      recent_post_ids = Post.where("created_at > ?", 1.week.ago).pluck(:id)
      Comment.where(post_id: recent_post_ids)
      # Better:
      Comment.joins(:post).where(posts: { created_at: 1.week.ago.. })
    RUBY
  end

  def self.database_connection_pooling
    <<~RUBY
      # config/database.yml
      development:
        adapter: postgresql
        pool: 5              # Number of connections
        timeout: 5000
        queue_timeout: 5000

      production:
        adapter: postgresql
        pool: 25             # More in production
        timeout: 5000

      # Connection issues in Rails
      # "ActiveRecord::ConnectionNotAvailable"
      # - Pool exhausted
      # - Too many concurrent requests

      # Monitor connections
      ActiveRecord::Base.connection_pool.size
      ActiveRecord::Base.connection_pool.stat
      # => {:size=>5, :connections=>3, :busy=>1, :dead=>0, :idle=>2}
    RUBY
  end
end

class DatabaseOptimizationExercise3
  def self.database_denormalization
    <<~RUBY
      # Denormalization: Add redundant data for performance
      # Trade-off: More storage, must keep in sync

      # Normal schema
      class User < ApplicationRecord
        has_many :posts
      end

      class Post < ApplicationRecord
        belongs_to :user
      end

      # Denormalized - cache author name in posts
      class CreatePosts < ActiveRecord::Migration[6.0]
        def change
          create_table :posts do |t|
            t.string :author_name  # Denormalized!
            t.references :user
            t.timestamps
          end
        end
      end

      # Keep in sync with callbacks
      class Post < ApplicationRecord
        belongs_to :user
        before_save :sync_author_name

        private

        def sync_author_name
          self.author_name = user.name if user
        end
      end

      # Now posts can be fetched without joining users
      Post.select(:id, :title, :author_name)  # No JOIN needed
    RUBY
  end
end

# Solution Functions
def solution_indexing
  puts DatabaseOptimizationExercise1.database_indexing
end

def solution_query_optimization
  puts DatabaseOptimizationExercise2.query_optimization
end

if __FILE__ == $0
  puts "===== DATABASE OPTIMIZATION EXERCISES ====="
  solution_indexing
end
