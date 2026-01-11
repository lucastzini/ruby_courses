require_relative '../exercises'

describe 'Background Jobs Exercises' do
  describe 'Exercise 1: Sidekiq & Active Job' do
    it 'has sidekiq gem' do
      sidekiq = BackgroundJobsExercise1.sidekiq_setup
      expect(sidekiq).to include("gem 'sidekiq'")
      expect(sidekiq).to include('SendEmailJob < ApplicationJob')
      expect(sidekiq).to include('perform_later')
    end

    it 'has active job' do
      aj = BackgroundJobsExercise1.active_job_basics
      expect(aj).to include('ApplicationJob')
      expect(aj).to include('queue_as :default')
      expect(aj).to include('perform_later')
    end
  end

  describe 'Exercise 2: Error Handling & Recurring Jobs' do
    it 'has error handling' do
      errors = BackgroundJobsExercise2.job_error_handling
      expect(errors).to include('retry_on')
      expect(errors).to include('discard_on')
      expect(errors).to include('sidekiq_options retry:')
    end

    it 'has recurring jobs' do
      recurring = BackgroundJobsExercise2.recurring_jobs
      expect(recurring).to include("gem 'whenever'")
      expect(recurring).to include('every 1.hour')
      expect(recurring).to include('sidekiq-scheduler')
    end
  end
end
