# Forms & Validation - Custom Validations - Exercises
# Master creating custom validators for advanced data integrity

class CustomValidationsExercise1
  def self.custom_validate_method
    <<~RUBY
      class Post < ApplicationRecord
        validate :body_longer_than_title

        private

        def body_longer_than_title
          if body.present? && title.present?
            if body.length <= title.length
              errors.add(:body, "must be longer than title")
            end
          end
        end
      end

      # Usage:
      post = Post.new(title: "Long Title", body: "Short")
      post.valid? # => false
      post.errors.messages # => { body: ["must be longer than title"] }
    RUBY
  end

  def self.custom_validator_class
    <<~RUBY
      class UrlValidator < ActiveModel::Validator
        def validate(record)
          unless record.url =~ /\Ahttps?:\/\/.+\z/
            record.errors.add(:url, "must be a valid URL")
          end
        end
      end

      class Post < ApplicationRecord
        validates_with UrlValidator
      end

      # Usage:
      Post.new(url: "not-a-url").valid? # => false
    RUBY
  end

  def self.validator_with_options
    <<~RUBY
      class RangeValidator < ActiveModel::EachValidator
        def validate_each(record, attribute, value)
          options[:in] ||= (0..100)
          unless options[:in].include?(value)
            record.errors.add(attribute, "must be between #{options[:in]}")
          end
        end
      end

      class Product < ApplicationRecord
        validates :stock, range: { in: 0..1000 }
        validates :rating, range: { in: 1..5 }
      end
    RUBY
  end
end

class CustomValidationsExercise2
  def self.conditional_validation
    <<~RUBY
      class Post < ApplicationRecord
        validates :body, presence: true, if: :published?
        validates :slug, presence: true, if: :published?
        validates :tags, presence: true, unless: :draft?

        def published?
          published_at.present? && published_at <= Time.current
        end

        def draft?
          status == 'draft'
        end
      end

      # Complex condition
      class Subscription < ApplicationRecord
        validates :card_number, presence: true,
          if: proc { |s| s.payment_method == 'credit_card' }
      end
    RUBY
  end

  def self.cross_attribute_validation
    <<~RUBY
      class User < ApplicationRecord
        validate :password_confirmation_matches
        validate :email_not_same_as_username

        private

        def password_confirmation_matches
          if password != password_confirmation
            errors.add(:password_confirmation, "must match password")
          end
        end

        def email_not_same_as_username
          if email == username
            errors.add(:email, "cannot be same as username")
          end
        end
      end
    RUBY
  end
end

class CustomValidationsExercise3
  def self.association_validation
    <<~RUBY
      class Post < ApplicationRecord
        has_many :comments
        validates_associated :comments

        # Only validate if comments are present
        validates_associated :comments, if: :comments_changed?
      end

      class Comment < ApplicationRecord
        belongs_to :post
        validates :body, presence: true
      end

      # Usage:
      post = Post.new(comments: [Comment.new])
      post.valid? # => false (comment body missing)
    RUBY
  end

  def self.uniqueness_scoped
    <<~RUBY
      class Email < ApplicationRecord
        belongs_to :user
        validates :address, uniqueness: { scope: :user_id,
                                          message: "already in user's list" }
      end

      # Also validate case-insensitively
      class User < ApplicationRecord
        validates :username, uniqueness: { case_sensitive: false }
      end

      # Allow nil
      class Post < ApplicationRecord
        validates :slug, uniqueness: true, allow_nil: true
      end
    RUBY
  end
end

class CustomValidationsExercise4
  def self.regex_validation
    <<~RUBY
      class User < ApplicationRecord
        validates :username, format: { with: /\A[a-z0-9_]{3,20}\z/,
                                       message: "invalid username format" }
        validates :slug, format: { with: /\A[a-z0-9\-]+\z/ }

        # Allow blank
        validates :bio, format: { with: /\A[a-z\s]*\z/,
                                  allow_blank: true }
      end
    RUBY
  end

  def self.numeric_validation
    <<~RUBY
      class Product < ApplicationRecord
        validates :price, numericality: { greater_than: 0 }
        validates :rating, numericality: { greater_than_or_equal_to: 1,
                                           less_than_or_equal_to: 5,
                                           only_integer: true }
        validates :discount, numericality: { greater_than_or_equal_to: 0,
                                             less_than_or_equal_to: 100 }
      end
    RUBY
  end
end

class CustomValidationsExercise5
  def self.validation_error_messages
    <<~RUBY
      class Post < ApplicationRecord
        validates :title, presence: { message: "can't be blank" }
        validates :body, length: { minimum: 10,
                                   too_short: "must be at least %{count} chars" }
        validates :tags, length: { maximum: 5,
                                   too_long: "limited to %{count} tags" }
      end

      # Custom messages
      post = Post.new
      post.valid?
      post.errors.full_messages
      # => ["Title can't be blank", "Body must be at least 10 chars"]
    RUBY
  end

  def self.validation_groups
    <<~RUBY
      class User < ApplicationRecord
        validates :username, presence: true
        validates :email, presence: true, on: :create
        validates :password, presence: true, on: :create
        validates :current_password, presence: true, on: :update_password
      end

      # Usage:
      user = User.new(username: "john")
      user.valid?(:create)  # => false (email missing)
      user.valid?           # => false (email missing)

      user.email = "john@example.com"
      user.valid?(:create)  # => false (password missing)
    RUBY
  end
end

# Solution Functions
def solution_custom_validate
  puts CustomValidationsExercise1.custom_validate_method
end

def solution_conditional
  puts CustomValidationsExercise2.conditional_validation
end

if __FILE__ == $0
  puts "===== CUSTOM VALIDATIONS EXERCISES ====="
  solution_custom_validate
end
