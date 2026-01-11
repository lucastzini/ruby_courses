# Database Models - Callbacks & Hooks - Exercises
# Master model callbacks for automatic behavior

class CallbacksExercise1
  def self.lifecycle_callbacks
    <<~RUBY
      class Post < ApplicationRecord
        before_create :set_defaults
        before_save :validate_state
        before_destroy :archive_before_delete
        after_create :send_notification
        after_update :log_changes
        after_destroy :cleanup

        private

        def set_defaults
          self.status = 'draft' if status.nil?
          self.view_count = 0
        end

        def validate_state
          # Custom validation logic
        end

        def archive_before_delete
          # Save to archive table
          Archive.create(post_data: attributes)
        end

        def send_notification
          UserMailer.post_created_email(self).deliver_later
        end

        def log_changes
          Rails.logger.info "Post updated: #{id}"
        end

        def cleanup
          # Delete associated data
          Comments.where(post_id: id).delete_all
        end
      end
    RUBY
  end

  def self.callback_conditions
    <<~RUBY
      class Post < ApplicationRecord
        # Conditional callbacks
        before_save :set_slug, if: :title_changed?
        before_save :publish, if: :should_publish?
        after_destroy :cleanup, unless: :archived?

        def should_publish?
          published_at < Time.current && !published?
        end

        def set_slug
          self.slug = title.parameterize
        end

        def publish
          self.published = true
        end

        def cleanup
          # Cleanup logic
        end
      end
    RUBY
  end

  def self.halt_execution
    <<~RUBY
      class Post < ApplicationRecord
        before_save :check_permissions
        before_destroy :check_if_deletable

        def check_permissions
          if !current_user.admin? && user_id != current_user.id
            throw :abort  # Stops save
          end
        end

        def check_if_deletable
          if published?
            errors.add(:base, 'Cannot delete published posts')
            throw :abort
          end
        end
      end
    RUBY
  end
end

class CallbacksExercise2
  def self.association_callbacks
    <<~RUBY
      class User < ApplicationRecord
        has_many :posts, dependent: :destroy
        # Automatically deletes all posts when user is deleted

        has_many :comments, dependent: :nullify
        # Sets comment user_id to NULL when user deleted
      end

      class Post < ApplicationRecord
        belongs_to :user
        has_many :comments, dependent: :destroy

        after_create { user.increment!(:post_count) }
        after_destroy { user.decrement!(:post_count) }
      end
    RUBY
  end

  def self.transaction_callbacks
    <<~RUBY
      class Post < ApplicationRecord
        after_commit :send_email_on_create, on: :create
        after_rollback :log_error

        private

        def send_email_on_create
          # Only sent if transaction succeeds
          PostMailer.creation_email(self).deliver_later
        end

        def log_error
          Rails.logger.error "Post save failed: #{errors.full_messages}"
        end
      end
    RUBY
  end
end

class CallbacksExercise3
  def self.custom_callbacks
    <<~RUBY
      class Post < ApplicationRecord
        define_callbacks :publish
        define_callbacks :unpublish

        def publish!
          run_callbacks(:publish) do
            self.published = true
            save
          end
        end

        def unpublish!
          run_callbacks(:unpublish) do
            self.published = false
            save
          end
        end
      end

      class PostObserver
        def self.on_post_publish(post)
          UserMailer.post_published_email(post.user).deliver_later
        end
      end
    RUBY
  end

  def self.observer_pattern
    <<~RUBY
      # ActiveRecord::Observer pattern (Rails 3.0+)
      # Generally better to use callbacks or services

      class Post < ApplicationRecord
        after_create :notify_subscribers
        after_update :notify_on_changes

        private

        def notify_subscribers
          subscribers.each do |user|
            UserMailer.new_post(user, self).deliver_later
          end
        end

        def notify_on_changes
          if published_changed?
            notify_followers
          end
        end
      end
    RUBY
  end
end

class CallbacksExercise4
  def self.callback_best_practices
    [
      'Keep callbacks simple and focused',
      'Move complex logic to service objects',
      'Avoid callbacks with side effects in tests',
      'Use after_commit for external integrations',
      'Be careful with before_destroy callbacks',
      'Test callbacks thoroughly',
      'Prefer conditional callbacks over if statements',
      'Use halt :abort to prevent operations',
      'Consider using observers for complex logic'
    ]
  end

  def self.anti_patterns
    <<~RUBY
      # ANTI-PATTERN: Too much logic in callbacks
      class Post < ApplicationRecord
        before_save do
          self.slug = title.parameterize
          self.excerpt = content[0..100]
          notify_followers if published_changed?
          update_cache
          generate_thumbnail
        end
      end

      # BETTER: Service object
      class PublishPostService
        def initialize(post)
          @post = post
        end

        def call
          @post.update(published: true)
          generate_slug
          notify_followers
          update_cache
        end

        private

        def generate_slug
          @post.update(slug: @post.title.parameterize)
        end

        def notify_followers
          # Send notifications
        end

        def update_cache
          Rails.cache.delete("post_#{@post.id}")
        end
      end

      # Usage:
      PublishPostService.new(post).call
    RUBY
  end
end

# Solution Functions
def solution_lifecycle
  puts CallbacksExercise1.lifecycle_callbacks
end

def solution_associations
  puts CallbacksExercise2.association_callbacks
end

def solution_best_practices
  puts CallbacksExercise4.callback_best_practices
end

if __FILE__ == $0
  puts "===== CALLBACKS EXERCISES ====="
  solution_lifecycle
end
