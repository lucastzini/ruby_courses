# Performance - N+1 Queries - Exercises
# Master eliminating the N+1 query problem

class NPlusOneExercise1
  def self.identifying_nplus_one
    <<~RUBY
      # N+1 Query Problem: 1 query to fetch parent, N queries for children

      # BAD - N+1 queries
      posts = Post.all  # 1 query: SELECT * FROM posts
      posts.each do |post|
        puts post.user.name  # N queries: SELECT * FROM users WHERE id = X
      end
      # Total: 1 + N queries

      # Console output:
      # Post Load (0.5ms) SELECT "posts".* FROM "posts"
      # User Load (0.3ms) SELECT "users".* FROM "users" WHERE "id" = 1
      # User Load (0.3ms) SELECT "users".* FROM "users" WHERE "id" = 2
      # User Load (0.3ms) SELECT "users".* FROM "users" WHERE "id" = 3

      # GOOD - Using includes (eager loading)
      posts = Post.includes(:user)  # 2 queries: posts + users
      posts.each do |post|
        puts post.user.name  # No additional queries
      end
    RUBY
  end

  def self.eager_loading_strategies
    <<~RUBY
      # 1. includes() - Eager load association
      posts = Post.includes(:user, :comments)
      posts.each do |post|
        puts post.user.name
        post.comments.each { |c| puts c.body }
      end

      # 2. joins() - Inner join (for filtering)
      posts = Post.joins(:user).where(users: { active: true })
      # Filters posts by active users

      # 3. preload() - Explicit eager load
      posts = Post.preload(:user)
      # Always separate queries, never uses conditions on association

      # 4. eager_load() - Left outer join
      posts = Post.eager_load(:user)
      # Creates join, useful for filtering with WHERE

      # 5. select specific columns (reduce memory)
      posts = Post.select(:id, :title, :user_id).includes(:user)

      # Nested associations
      posts = Post.includes(user: :profile, comments: :author)
      # user -> profile relationship
      # comments -> author relationship
    RUBY
  end
end

class NPlusOneExercise2
  def self.nplus_one_in_views
    <<~ERB
      <!-- BAD - N+1 in template -->
      <% @posts.each do |post| %>
        <h2><%= post.title %></h2>
        <p>By <%= post.user.name %></p>  <!-- N queries -->
        <% post.comments.each do |comment| %>
          <p><%= comment.body %></p>  <!-- More N queries -->
        <% end %>
      <% end %>

      <!-- GOOD - Eager load in controller -->
      <!-- app/controllers/posts_controller.rb -->
      def index
        @posts = Post.includes(:user, :comments)
      end

      <!-- Then use in template - no additional queries -->
      <% @posts.each do |post| %>
        <h2><%= post.title %></h2>
        <p>By <%= post.user.name %></p>  <!-- Already loaded -->
        <% post.comments.each do |comment| %>
          <p><%= comment.body %></p>  <!-- Already loaded -->
        <% end %>
      <% end %>
    ERB
  end

  def self.counter_cache_instead_of_count
    <<~RUBY
      # BAD - Counts every time
      @post = Post.first
      @comment_count = @post.comments.count  # SQL: SELECT COUNT(*) FROM comments

      # GOOD - Use counter_cache
      class Comment < ApplicationRecord
        belongs_to :post, counter_cache: true
      end

      class Post < ApplicationRecord
        # Add comments_count column to posts table
        has_many :comments
      end

      @post = Post.first
      @comment_count = @post.comments_count  # No query!
    RUBY
  end
end

class NPlusOneExercise3
  def self.detecting_nplus_one_in_tests
    <<~RUBY
      # Use bullet gem to detect N+1
      # Gemfile
      group :development, :test do
        gem 'bullet'
      end

      # config/initializers/bullet.rb
      if defined?(Bullet)
        Bullet.enable = true
        Bullet.alert = true
        Bullet.console = true
        Bullet.rails_logger = true
      end

      # Rspec with bullet
      describe PostsController do
        describe "GET #index" do
          it "does not have N+1 queries" do
            create_list(:post, 5)

            expect {
              get :index
            }.not_to raise_error(Bullet::Notification::UnoptimizedQueryError)
          end
        end
      end

      # Query analyzer in tests
      describe "Post performance" do
        it "loads posts with users efficiently" do
          posts = create_list(:post, 10)

          expect {
            posts.each { |p| p.user.name }
          }.to make_database_queries(1) # With includes
        end
      end
    RUBY
  end

  def self.complex_nplus_one
    <<~RUBY
      # Complex N+1 case with callbacks
      class Post < ApplicationRecord
        has_many :comments
        after_create :notify_followers

        def notify_followers
          user.followers.each do |follower|  # N queries!
            UserMailer.new_post(follower, self).deliver_later
          end
        end
      end

      # BETTER - Optimize callback
      class Post < ApplicationRecord
        has_many :comments
        after_create :notify_followers

        def notify_followers
          # Eager load followers
          followers = user.followers.includes(:notifications)
          followers.each do |follower|
            UserMailer.new_post(follower, self).deliver_later
          end
        end
      end

      # OR - Move to background job
      class PostCreatedJob < ApplicationJob
        def perform(post_id)
          post = Post.find(post_id)
          post.user.followers.find_each do |follower|
            UserMailer.new_post(follower, post).deliver_later
          end
        end
      end

      class Post < ApplicationRecord
        after_create { PostCreatedJob.perform_later(id) }
      end
    RUBY
  end
end

# Solution Functions
def solution_identifying_nplus_one
  puts NPlusOneExercise1.identifying_nplus_one
end

def solution_eager_loading
  puts NPlusOneExercise1.eager_loading_strategies
end

if __FILE__ == $0
  puts "===== N+1 QUERIES EXERCISES ====="
  solution_identifying_nplus_one
end
