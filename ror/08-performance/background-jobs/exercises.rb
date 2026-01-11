# Performance - Background Jobs - Exercises
# Master asynchronous processing with background jobs

class BackgroundJobsExercise1
  def self.sidekiq_setup
    <<~RUBY
      # Gemfile
      gem 'sidekiq'

      # config/sidekiq.yml
      development:
        :concurrency: 5
      production:
        :concurrency: 25
        :timeout: 25

      # config/initializers/sidekiq.rb
      Sidekiq.configure_server do |config|
        config.redis = { url: ENV['REDIS_URL'] || 'redis://localhost:6379/1' }
      end

      Sidekiq.configure_client do |config|
        config.redis = { url: ENV['REDIS_URL'] || 'redis://localhost:6379/1' }
      end

      # app/jobs/send_email_job.rb
      class SendEmailJob < ApplicationJob
        queue_as :default

        def perform(user_id)
          user = User.find(user_id)
          UserMailer.welcome_email(user).deliver_now
        end
      end

      # Usage
      SendEmailJob.perform_later(user.id)
      SendEmailJob.set(wait: 1.hour).perform_later(user.id)
      SendEmailJob.set(queue: :urgent).perform_later(user.id)

      # Run sidekiq
      # bundle exec sidekiq
    RUBY
  end

  def self.active_job_basics
    <<~RUBY
      # ActiveJob - Unified interface for background jobs
      # config/environments/production.rb
      config.active_job.queue_adapter = :sidekiq

      # Generate job
      rails generate job send_notification

      # app/jobs/send_notification_job.rb
      class SendNotificationJob < ApplicationJob
        queue_as :default
        sidekiq_options retry: 5

        def perform(user_id, message)
          user = User.find(user_id)
          user.notify(message)
        end
      end

      # Enqueue
      SendNotificationJob.perform_later(user.id, "Message")
      SendNotificationJob.set(wait: 2.hours).perform_later(user.id, "Message")

      # In controller
      class UsersController < ApplicationController
        def create
          @user = User.new(user_params)
          if @user.save
            SendNotificationJob.perform_later(@user.id)
            SendWelcomeEmailJob.perform_later(@user.id)
            redirect_to @user
          end
        end
      end
    RUBY
  end
end

class BackgroundJobsExercise2
  def self.job_error_handling
    <<~RUBY
      # Handle job failures
      class SendEmailJob < ApplicationJob
        queue_as :default
        sidekiq_options retry: 5

        # Automatic retries: 5 attempts with exponential backoff
        # 3 seconds, 18 seconds, 2 minutes, 15 minutes, 2 hours

        retry_on StandardError, wait: :exponentially_longer, attempts: 5
        retry_on Timeout::Error, wait: 1.minute, attempts: 3
        discard_on ArgumentError  # Don't retry

        def perform(user_id)
          user = User.find(user_id)
          UserMailer.welcome_email(user).deliver_now
        rescue StandardError => e
          Rails.logger.error "Failed to send email: #{e.message}"
          raise  # Re-raise to trigger retry
        end
      end
    RUBY
  end

  def self.recurring_jobs
    <<~RUBY
      # Recurring jobs with whenever gem
      # Gemfile
      gem 'whenever', require: false

      # config/schedule.rb
      every 1.hour do
        runner "Post.update_cache"
      end

      every 1.day, at: '2:00am' do
        runner "StatisticsJob.perform_later"
      end

      every 30.minutes do
        rake "sitemap:refresh"
      end

      # Or use sidekiq-scheduler
      # Gemfile
      gem 'sidekiq-scheduler'

      # config/sidekiq.yml
      :scheduler:
        enabled: true

      # config/sidekiq_schedule.yml
      update_cache:
        cron: '0 * * * *'
        class: CacheUpdateJob
        queue: default

      nightly_report:
        cron: '0 2 * * *'
        class: ReportJob
        args: ['daily']
        queue: reports
    RUBY
  end
end

# Solution Functions
def solution_sidekiq_setup
  puts BackgroundJobsExercise1.sidekiq_setup
end

def solution_active_job
  puts BackgroundJobsExercise1.active_job_basics
end

if __FILE__ == $0
  puts "===== BACKGROUND JOBS EXERCISES ====="
  solution_sidekiq_setup
end
