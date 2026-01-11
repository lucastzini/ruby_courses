# Background Jobs

## Objective
Process long-running tasks asynchronously to keep web requests fast.

## Prerequisites
- 01-fundamentals/hello-rails
- 02-database-models/associations

## Key Concepts
- Active Job framework
- Job queuing and execution
- Sidekiq, DelayedJob, and other backends
- Retry logic and error handling
- Monitoring and logging jobs

## How to Use These Exercises
Run the exercises file:
```bash
ruby exercises.rb
```

Run the test suite:
```bash
bundle exec rspec spec/exercises_spec.rb
```

## What You'll Learn
You'll learn to offload time-consuming operations like sending emails or processing uploads to background jobs, improving user experience by keeping web responses fast.

## Learning Resources
- [Rails Active Job Guide](https://guides.rubyonrails.org/active_job_basics.html)
- [Sidekiq Documentation](https://sidekiq.org/)
