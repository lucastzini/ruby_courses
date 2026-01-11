# Database Models - Validations - Exercises
# Master data validation and constraints

class ValidationsExercise1
  def self.presence_validations
    <<~RUBY
      class User < ApplicationRecord
        validates :name, presence: true
        validates :email, presence: true
        validates :password_digest, presence: true, 
                  message: 'cannot be blank'
      end

      class Post < ApplicationRecord
        validates :title, presence: true
        validates :content, presence: true, 
                  length: { minimum: 10 }
      end

      # Usage:
      user = User.new
      user.valid?          # => false
      user.errors.full_messages
      # => ["Name can't be blank", "Email can't be blank"]
    RUBY
  end

  def self.format_validations
    <<~RUBY
      class User < ApplicationRecord
        validates :email, format: { 
          with: URI::MailTo::EMAIL_REGEXP,
          message: 'must be a valid email'
        }

        validates :username, format: {
          with: /\A[a-zA-Z0-9_]+\z/,
          message: 'only allows letters, numbers, underscores'
        }

        validates :url, format: {
          with: URI::DEFAULT_PARSER.make_regexp,
          message: 'must be a valid URL'
        }
      end
    RUBY
  end

  def self.length_validations
    <<~RUBY
      class User < ApplicationRecord
        validates :password, length: { minimum: 8 }
        validates :name, length: { maximum: 50 }
        validates :title, length: { in: 5..100 }
        validates :code, length: { is: 6 }
      end
    RUBY
  end

  def self.uniqueness_validations
    <<~RUBY
      class User < ApplicationRecord
        validates :email, uniqueness: true
        validates :username, uniqueness: { case_sensitive: false }
        validates :slug, uniqueness: { 
          scope: :blog_id,
          message: 'should be unique per blog'
        }
      end
    RUBY
  end
end

class ValidationsExercise2
  def self.custom_validations
    <<~RUBY
      class Post < ApplicationRecord
        validate :published_at_is_in_future, if: :published?
        validate :content_not_spam
        validate :user_has_active_subscription

        private

        def published_at_is_in_future
          if published_at < Time.current
            errors.add(:published_at, 'must be in the future')
          end
        end

        def content_not_spam
          if content.downcase.include?('viagra')
            errors.add(:content, 'contains spam keywords')
          end
        end

        def user_has_active_subscription
          unless user.subscription.active?
            errors.add(:user, 'must have active subscription')
          end
        end
      end
    RUBY
  end

  def self.custom_validator_class
    <<~RUBY
      class URLValidator < ActiveModel::Validator
        def validate(record)
          unless record.url.match?(URI::DEFAULT_PARSER.make_regexp)
            record.errors.add(:url, 'is not a valid URL')
          end
        end
      end

      class Post < ApplicationRecord
        validates_with URLValidator
      end

      # Reusable across models
      class Page < ApplicationRecord
        validates_with URLValidator
      end
    RUBY
  end
end

class ValidationsExercise3
  def self.conditional_validations
    <<~RUBY
      class Post < ApplicationRecord
        validates :content, presence: true, if: :published?
        validates :published_at, presence: true, if: :published?
        validates :draft_notes, presence: true, unless: :published?

        # if/unless with proc
        validates :premium_content, presence: true, 
                  if: proc { |post| post.user.premium? }

        # on: :create only validates on create
        validates :slug, presence: true, on: :create
        validates :updated_reason, presence: true, on: :update
      end
    RUBY
  end

  def self.numericality_validations
    <<~RUBY
      class Product < ApplicationRecord
        validates :price, numericality: { greater_than: 0 }
        validates :rating, numericality: { 
          greater_than_or_equal_to: 1,
          less_than_or_equal_to: 5
        }
        validates :quantity, numericality: { only_integer: true }
      end
    RUBY
  end
end

class ValidationsExercise4
  def self.association_validations
    <<~RUBY
      class Post < ApplicationRecord
        belongs_to :user
        has_many :comments

        validates :user, presence: true
        validates :user_id, presence: true
        validates_associated :comments
      end

      class Comment < ApplicationRecord
        belongs_to :post
        belongs_to :user

        validates :post, presence: true
        validates :user, presence: true
      end

      # Usage:
      post = Post.new
      post.valid?  # => false because user is missing
      post.errors.full_messages
      # => ["User can't be blank"]
    RUBY
  end

  def self.inclusion_validations
    <<~RUBY
      class Post < ApplicationRecord
        validates :status, inclusion: { 
          in: %w(draft published archived),
          message: '%{value} is not valid'
        }

        ALLOWED_STATUSES = %w(draft published archived).freeze

        validates :status, inclusion: { in: ALLOWED_STATUSES }
      end
    RUBY
  end
end

class ValidationsExercise5
  def self.validation_callbacks
    <<~RUBY
      class User < ApplicationRecord
        before_validation :downcase_email
        before_validation :generate_slug, on: :create
        after_validation :log_errors

        validates :email, presence: true

        private

        def downcase_email
          self.email = email.downcase
        end

        def generate_slug
          self.slug = name.parameterize
        end

        def log_errors
          if invalid?
            Rails.logger.warn "Validation failed: #{errors.full_messages}"
          end
        end
      end
    RUBY
  end
end

class ValidationsExercise6
  def self.database_constraints
    <<~RUBY
      # app/models/user.rb
      class User < ApplicationRecord
        validates :email, presence: true, uniqueness: true
        validates :name, presence: true
      end

      # db/migrate/[timestamp]_create_users.rb
      class CreateUsers < ActiveRecord::Migration[6.0]
        def change
          create_table :users do |t|
            t.string :email, null: false
            t.string :name, null: false

            t.timestamps
          end

          add_index :users, :email, unique: true
        end
      end

      # Both validations AND database constraints
      # - Validation: app-level, for user feedback
      # - Constraint: database-level, for data integrity
    RUBY
  end

  def self.validation_error_handling
    <<~RUBY
      # In controller
      class UsersController < ApplicationController
        def create
          @user = User.new(user_params)

          if @user.save
            redirect_to @user, notice: 'User created'
          else
            # @user.errors is an ActiveModel::Errors object
            @user.errors.each do |attribute, message|
              puts "#{attribute}: #{message}"
            end
            render :new, status: :unprocessable_entity
          end
        end

        private

        def user_params
          params.require(:user).permit(:name, :email, :password)
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_presence
  puts ValidationsExercise1.presence_validations
end

def solution_custom
  puts ValidationsExercise2.custom_validations
end

def solution_conditional
  puts ValidationsExercise3.conditional_validations
end

if __FILE__ == $0
  puts "===== VALIDATIONS EXERCISES ====="
  solution_presence
end
