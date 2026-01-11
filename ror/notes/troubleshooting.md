# Troubleshooting Common Rails Issues

Solutions to frequent problems faced by Rails developers.

## Database Issues

### Migrations Won't Run
```bash
# Check migration status
rails db:migrate:status

# Rollback and retry
rails db:rollback STEP=1
rails db:migrate

# Reset database (WARNING: Deletes all data)
rails db:reset

# Resolve conflicts
rails db:migrate:redo
```

### "PG Error: column does not exist"
```bash
# You forgot to run migrations
rails db:migrate

# Or in production
bundle exec rake db:migrate RAILS_ENV=production
```

### Corrupted Migrations
```bash
# If a migration is causing issues, you can mark it as successful without running it
rails db:migrate:up VERSION=20230101000000
```

## Server Issues

### Port Already in Use
```bash
# Use a different port
rails server -p 3001

# Find process using port 3000
lsof -i :3000

# Kill the process
kill -9 <PID>
```

### Cannot Find Rails Command
```bash
# Make sure you're in the Rails app directory
cd /path/to/rails/app

# Or use bundle exec
bundle exec rails server
```

### Bundler Issues
```bash
# Reinstall gems
bundle install

# Update gems
bundle update

# Clear bundle cache
bundle cache --prune
```

## Asset Pipeline Issues

### JavaScript Not Loading
```bash
# Recompile assets
rails assets:precompile

# Clear compiled assets
rails assets:clobber

# In development, assets compile automatically
# Make sure require_tree is in application.js
```

### CSS Not Updating
```bash
# Clear cache
rails tmp:clear

# Restart server
# Press Ctrl+C then rails s
```

## Authentication Issues

### Devise User Not Persisting
```ruby
# Make sure devise migration was run
rails db:migrate

# Check database has users table
rails db:schema

# In routes.rb, make sure devise is configured
devise_for :users

# In user model
class User < ApplicationRecord
  devise :database_authenticatable, :registerable
end
```

### "Couldn't find User with id=..."
```ruby
# Error means user_id doesn't exist in database
# Check if user was actually saved
user.save  # Returns false if validation failed
user.errors.full_messages  # See error details

# Or in console
User.find_by(id: params[:id])  # Use find_by instead of find
```

## Model Issues

### Validation Not Working
```ruby
# Make sure validation is spelled correctly
validates :email, presence: true  # Good
validates :email, :presence => true  # Old syntax, still works
validates :email, presense: true  # Typo - won't work!

# Test in console
user = User.new(email: '')
user.valid?  # Returns false
user.errors.full_messages
```

### Callback Not Firing
```ruby
# Make sure callback is correct
before_save :clean_data  # Good
beforsave :clean_data    # Typo - won't work!
before_save { self.data = data.downcase }  # Inline callback

# Test in console
user = User.new
user.save  # Trigger before_save callbacks
```

## Migration Issues

### Can't Delete Column
```ruby
class RemoveEmailFromUsers < ActiveRecord::Migration[6.0]
  def change
    remove_column :users, :email, :string
  end
end

# Error: "can't reverse migration"
# Solution: Use up/down instead of change
def up
  remove_column :users, :email
end

def down
  add_column :users, :email, :string
end
```

### Add Foreign Key Error
```ruby
# Make sure referenced table exists
class CreateComments < ActiveRecord::Migration[6.0]
  def change
    create_table :comments do |t|
      t.references :post, foreign_key: true  # 'posts' table must exist
    end
  end
end
```

## View Issues

### Partial Not Found
```erb
<!-- Error: "posts/_card.html.erb not found" -->
<!-- Make sure file exists in correct location -->
<!-- app/views/posts/_card.html.erb -->

<!-- Correct usage -->
<%= render 'posts/card', post: @post %>
<%= render 'card', post: @post %>  <!-- From same directory -->
```

### Instance Variable Undefined
```erb
<!-- Error: undefined method `title' for nil:NilClass -->
<!-- Make sure instance variable is set in controller -->

<!-- Controller -->
def show
  @post = Post.find(params[:id])  # Set @post
end

<!-- View -->
<%= @post.title %>  <!-- Will work now -->
```

### Loop Not Rendering
```erb
<!-- Nothing displays -->
<% @posts.each do |post| %>
  <p><%= post.title %></p>
<% end %>

<!-- Debug -->
<%= @posts.inspect %>
<!-- Likely: @posts is nil, empty, or not set in controller -->
```

## Performance Issues

### Slow Page Load (N+1 Queries)
```ruby
# Bad - queries database for each user
@posts = Post.all
@posts.each do |post|
  puts post.user.name  # N queries
end

# Good - load users with posts
@posts = Post.includes(:user)
@posts.each do |post|
  puts post.user.name  # 1 query
end

# Check with Bullet gem
gem 'bullet'
# Bullet warns about N+1 queries in development
```

### Memory Usage Growing
```ruby
# Use find_each for large datasets
User.find_each do |user|
  user.process
end

# Instead of
User.all.each do |user|
  user.process
end
```

### Slow Tests
```bash
# Run specific test
rspec spec/models/post_spec.rb

# Run with fail-fast
rspec --fail-fast

# Run only changed tests
rspec --only-failures

# Check test coverage
rspec --coverage
```

## Testing Issues

### Test Fails in CI but Passes Locally
```ruby
# Often database-related
# Make sure test database is created
rails db:test:prepare

# Check test database configuration
cat config/database.yml

# Some tips:
# - Ensure atomic transactions
# - Don't rely on state between tests
# - Use fixtures or factories consistently
```

### Fixture Not Loading
```ruby
# Make sure fixture file exists
# test/fixtures/posts.yml

# Use in test
def test_post_exists
  post = posts(:post_one)  # From fixture
  assert post.valid?
end
```

## Gem/Dependency Issues

### Gem Won't Install
```bash
# Check if gem is available
gem search devise

# Try updating rubygems
gem update --system

# Check Ruby version requirements
gem info devise

# Use specific version
gem 'devise', '4.8.1'
```

### Conflicting Dependencies
```bash
# See conflict
bundle install
# Look at "Gems that have been updated"

# Resolve by updating specific gem
bundle update devise

# Or lock to compatible versions
gem 'devise', '~> 4.8'
```

## Deployment Issues

### "Assets Precompile Failed"
```bash
# Test locally
rails assets:precompile RAILS_ENV=production

# Check for JavaScript errors
rails webpacker:compile

# In production, make sure assets:precompile runs
rake assets:precompile
```

### Database Migration Failed in Production
```bash
# Check migration status
heroku run rails db:migrate:status

# Rollback and check
heroku run rails db:rollback
heroku run rails db:migrate

# Check logs
heroku logs --tail
```

## Rails Console Debugging

```bash
# Start console
rails console

# Find specific record
post = Post.find(1)

# Check validations
post.valid?
post.errors.full_messages

# Reload object from database
post.reload

# Check associations
post.user
post.comments.count

# Make changes
post.update(title: 'New')

# Rollback (doesn't affect database)
# Just exit the session without saving

# Reload all code
reload!
```

## General Debugging Tips

1. **Check the Error Message** - Read it carefully, usually tells you what's wrong
2. **Look at Stack Trace** - Find where error originated
3. **Use Rails Console** - Test code in isolation
4. **Print Debug Info** - Use puts or p in code
5. **Check Logs** - Look at log/development.log
6. **Restart Server** - Fixes many environment issues
7. **Migrate Database** - Forgot to run migrations?
8. **Clear Cache** - rails tmp:clear
9. **Check Config** - Review config/routes.rb, database.yml
10. **Search Stack Overflow** - Someone probably had same issue

## Getting Help

1. **Detailed Error Message** - What exactly failed?
2. **Minimal Example** - Reproduce with least code
3. **Full Stack Trace** - Show complete error
4. **Ruby/Rails Version** - Important for compatibility
5. **What You Tried** - What solutions didn't work?
6. **Expected vs Actual** - What should happen vs what does?

Good resources:
- [Rails API Docs](https://api.rubyonrails.org)
- [Rails Guides](https://guides.rubyonrails.org)
- [Stack Overflow Rails Tag](https://stackoverflow.com/questions/tagged/ruby-on-rails)
- [Ruby Community Slack](https://rubyonrails-link.herokuapp.com/)

