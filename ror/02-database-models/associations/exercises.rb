# Database Models - Associations - Exercises
# Master model relationships and associations

class AssociationsExercise1
  def self.one_to_many
    <<~RUBY
      class User < ApplicationRecord
        has_many :posts, dependent: :destroy
        validates :email, presence: true, uniqueness: true
      end

      class Post < ApplicationRecord
        belongs_to :user
        validates :title, presence: true
        validates :user_id, presence: true
      end

      # Usage in Rails console:
      user = User.first
      user.posts              # Get all posts by user
      user.posts.create(title: 'New Post')  # Create post for user

      post = Post.first
      post.user              # Get the post author
      post.user_id           # Get user ID
    RUBY
  end

  def self.has_many_through
    <<~RUBY
      class Post < ApplicationRecord
        has_many :comments
        has_many :comment_users, through: :comments, source: :user
      end

      class Comment < ApplicationRecord
        belongs_to :post
        belongs_to :user
      end

      class User < ApplicationRecord
        has_many :comments
      end

      # Usage:
      post = Post.first
      post.comments           # All comments on post
      post.comment_users      # All users who commented
    RUBY
  end

  def self.migration_example
    <<~RUBY
      # db/migrate/[timestamp]_create_posts.rb
      class CreatePosts < ActiveRecord::Migration[6.0]
        def change
          create_table :posts do |t|
            t.string :title, null: false
            t.text :content
            t.references :user, null: false, foreign_key: true
            t.boolean :published, default: false

            t.timestamps
          end
        end
      end
    RUBY
  end
end

class AssociationsExercise2
  def self.many_to_many
    <<~RUBY
      class Post < ApplicationRecord
        has_many :post_tags
        has_many :tags, through: :post_tags
      end

      class Tag < ApplicationRecord
        has_many :post_tags
        has_many :posts, through: :post_tags
      end

      class PostTag < ApplicationRecord
        belongs_to :post
        belongs_to :tag
      end

      # Usage:
      post = Post.first
      post.tags               # All tags for post
      post.tags.create(name: 'ruby')  # Add tag

      tag = Tag.find_by(name: 'rails')
      tag.posts               # All posts with this tag
    RUBY
  end

  def self.migration_join_table
    <<~RUBY
      # db/migrate/[timestamp]_create_post_tags.rb
      class CreatePostTags < ActiveRecord::Migration[6.0]
        def change
          create_table :post_tags do |t|
            t.references :post, null: false, foreign_key: true
            t.references :tag, null: false, foreign_key: true

            t.timestamps
          end

          add_index :post_tags, [:post_id, :tag_id], unique: true
        end
      end

      # Or using shorthand:
      create_join_table :posts, :tags do |t|
        t.index [:post_id, :tag_id], unique: true
      end
    RUBY
  end
end

class AssociationsExercise3
  def self.one_to_one
    <<~RUBY
      class User < ApplicationRecord
        has_one :profile, dependent: :destroy
      end

      class Profile < ApplicationRecord
        belongs_to :user
      end

      # Usage:
      user = User.first
      user.profile            # Get user's profile
      user.create_profile(bio: 'Hello')  # Create profile

      profile = Profile.first
      profile.user            # Get the user
    RUBY
  end

  def self.one_to_one_migration
    <<~RUBY
      class CreateProfiles < ActiveRecord::Migration[6.0]
        def change
          create_table :profiles do |t|
            t.references :user, null: false, foreign_key: true
            t.text :bio
            t.string :avatar_url

            t.timestamps
          end

          add_index :profiles, :user_id, unique: true
        end
      end
    RUBY
  end
end

class AssociationsExercise4
  def self.polymorphic_association
    <<~RUBY
      class Comment < ApplicationRecord
        belongs_to :commentable, polymorphic: true
        belongs_to :user
      end

      class Post < ApplicationRecord
        has_many :comments, as: :commentable
      end

      class Article < ApplicationRecord
        has_many :comments, as: :commentable
      end

      # Usage:
      post = Post.first
      post.comments           # Comments on post
      post.comments.create(content: 'Great post!', user_id: 1)

      article = Article.first
      article.comments        # Comments on article (same Comment model)

      # Query all comments
      Comment.where(commentable_type: 'Post')
    RUBY
  end

  def self.polymorphic_migration
    <<~RUBY
      class CreateComments < ActiveRecord::Migration[6.0]
        def change
          create_table :comments do |t|
            t.text :content
            t.references :user, null: false, foreign_key: true
            t.references :commentable, polymorphic: true, null: false

            t.timestamps
          end
        end
      end

      # Creates two columns:
      # commentable_id: integer
      # commentable_type: string ('Post', 'Article', etc)
    RUBY
  end
end

class AssociationsExercise5
  def self.self_join
    <<~RUBY
      class Employee < ApplicationRecord
        belongs_to :manager, class_name: 'Employee', optional: true
        has_many :subordinates, class_name: 'Employee', 
                 foreign_key: :manager_id
      end

      # Usage:
      manager = Employee.find(1)
      manager.subordinates        # All employees managed by this person

      employee = Employee.find(2)
      employee.manager            # The manager of this employee
    RUBY
  end

  def self.self_join_migration
    <<~RUBY
      class CreateEmployees < ActiveRecord::Migration[6.0]
        def change
          create_table :employees do |t|
            t.string :name, null: false
            t.references :manager, foreign_key: { to_table: :employees }

            t.timestamps
          end
        end
      end
    RUBY
  end
end

class AssociationsExercise6
  def self.association_callbacks
    <<~RUBY
      class User < ApplicationRecord
        has_many :posts, dependent: :destroy
        # When user is deleted, all posts are destroyed

        has_many :comments, dependent: :nullify
        # When user is deleted, comment user_id is set to NULL

        has_many :favorites
        validates_associated :favorites
      end

      class Post < ApplicationRecord
        belongs_to :user
        has_many :comments, dependent: :destroy

        before_destroy :backup_post
        after_create :notify_followers

        private

        def backup_post
          # Backup logic
        end

        def notify_followers
          # Send notifications
        end
      end
    RUBY
  end

  def self.cascading_deletes
    [
      "dependent: :destroy - delete associated records",
      "dependent: :nullify - set foreign key to NULL",
      "dependent: :delete_all - SQL DELETE without callbacks",
      "dependent: :restrict_with_error - prevent deletion if records exist",
      "dependent: :restrict_with_exception - raise exception if records exist"
    ]
  end
end

# Solution Functions
def solution_one_to_many
  puts AssociationsExercise1.one_to_many
end

def solution_many_to_many
  puts AssociationsExercise2.many_to_many
end

def solution_polymorphic
  puts AssociationsExercise4.polymorphic_association
end

if __FILE__ == $0
  puts "===== ASSOCIATIONS EXERCISES ====="
  solution_one_to_many
end
