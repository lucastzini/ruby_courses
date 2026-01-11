# Performance - Caching Strategies - Exercises
# Master Rails caching for performance

class CachingExercise1
  def self.page_caching
    <<~RUBY
      # Page caching - Cache entire HTML page
      class PostsController < ApplicationController
        def index
          @posts = Post.all
        end
        caches_page :index, :show
      end

      # Cache file created at: public/posts/index.html
      # Automatically served by web server
      # Expires with cache sweeper

      class PostsController < ApplicationController
        def create
          @post = Post.new(post_params)
          if @post.save
            expire_page :action => :index
            redirect_to @post
          else
            render :new
          end
        end

        def destroy
          @post = Post.find(params[:id])
          @post.destroy
          expire_page :action => [:index, :show], :id => @post.id
        end
      end

      # Note: Page caching is rarely used in modern Rails
      # Better to use HTTP caching headers + CDN
    RUBY
  end

  def self.action_caching
    <<~RUBY
      # Action caching (Rails 4+, deprecated, use HTTP caching)
      class PostsController < ApplicationController
        before_action :authenticate_user!, only: :show_private

        caches_action :show, :index
      end

      # Alternative: HTTP caching headers (RECOMMENDED)
      class PostsController < ApplicationController
        def show
          @post = Post.find(params[:id])
          expires_in 1.hour, public: true
          render @post
        end

        def show_private
          @post = Post.find(params[:id])
          expires_in 1.hour, private: true
          render @post
        end

        def index
          # Don't cache user-specific data
          fresh_when(Post.maximum(:updated_at))
        end
      end
    RUBY
  end
end

class CachingExercise2
  def self.fragment_caching
    <<~ERB
      <!-- Cache parts of view -->

      <!-- BAD: Cache entire page with user-specific info -->
      <%= cache do %>
        Welcome <%= current_user.name %>!
        <%= render @posts %>
      <% end %>

      <!-- GOOD: Fragment cache with key -->
      <%= cache(['posts', Post.maximum(:updated_at)]) do %>
        <%= render @posts %>
      <% end %>

      Welcome <%= current_user.name %>!

      <!-- Cache with user-specific key -->
      <%= cache(['user', current_user.id]) do %>
        <%= render current_user %>
      <% end %>

      <!-- Cache with conditional expiration -->
      <% @posts.each do |post| %>
        <%= cache(post) do %>  <!-- Cache key: views/post/1-20240101000000 -->
          <div class="post">
            <h2><%= post.title %></h2>
            <p><%= post.body %></p>
          </div>
        <% end %>
      <% end %>

      <!-- Manual cache key -->
      <%= cache("posts-#{@user.id}-#{@page}") do %>
        <!-- content -->
      <% end %>
    ERB
  end

  def self.collection_caching
    <<~ERB
      <!-- Efficient collection caching -->

      <!-- OLD: Caches entire collection -->
      <% cache(@posts) do %>
        <% @posts.each do |post| %>
          <%= render post %>
        <% end %>
      <% end %>

      <!-- NEW: Cache each item separately -->
      <%= render @posts %>

      <!-- post/_post.html.erb -->
      <% cache(post) do %>
        <div class="post">
          <h2><%= post.title %></h2>
        </div>
      <% end %>

      <!-- Rails expands to: -->
      <% cache(['posts', post]) do %>
        <!-- ... -->
      <% end %>

      <!-- Key includes: views/posts/123-20240101 -->
      <!-- Automatically busted when post updates -->
    ERB
  end
end

class CachingExercise3
  def self.rails_cache_store
    <<~RUBY
      # config/environments/production.rb

      # 1. Memory store (single process only)
      config.cache_store = :memory_store

      # 2. File store (slow, but persistent)
      config.cache_store = :file_store, '/var/rails/cache'

      # 3. Memcached (fast, distributed, common)
      config.cache_store = :mem_cache_store, 'localhost:11211'

      # 4. Redis (fast, distributed, supports more data types)
      config.cache_store = :redis_store, { url: ENV['REDIS_URL'] }

      # Usage in code
      Rails.cache.write('user_1', @user, expires_in: 1.hour)
      Rails.cache.read('user_1')
      Rails.cache.fetch('user_1') { User.find(1) }  # Write if missing

      # Atomic operations
      Rails.cache.increment('page_views')
      Rails.cache.decrement('remaining_quota')

      # Delete
      Rails.cache.delete('user_1')
      Rails.cache.clear  # All keys

      # Cache in models
      class User < ApplicationRecord
        def expensive_calculation
          Rails.cache.fetch("user_#{id}_calculation") do
            # Complex calculation
            x * y * z
          end
        end
      end
    RUBY
  end

  def self.cache_expiration
    <<~RUBY
      # Cache expiration strategies

      # 1. Time-based expiration
      Rails.cache.write('data', value, expires_in: 1.day)
      Rails.cache.write('session', value, expires_in: 30.minutes)

      # 2. Manual expiration
      def post_updated
        Rails.cache.delete("post_#{id}_summary")
      end

      class Post < ApplicationRecord
        after_update :clear_cache

        def clear_cache
          Rails.cache.delete("post_#{id}_summary")
          Rails.cache.delete("user_#{user_id}_posts")
        end
      end

      # 3. Sweeping (callback-based)
      class PostSweeper < ActionController::Caching::Sweeper
        observe Post

        def after_update(post)
          expire_cache_for(post)
        end

        def expire_cache_for(post)
          expire_fragment('posts_list')
        end
      end

      # 4. Cache busting with version
      def cache_key
        "post_#{id}_v#{version}"
      end

      def invalidate_cache
        increment!(:version)
      end
    RUBY
  end
end

# Solution Functions
def solution_page_caching
  puts CachingExercise1.page_caching
end

def solution_fragment_caching
  puts CachingExercise2.fragment_caching
end

if __FILE__ == $0
  puts "===== CACHING EXERCISES ====="
  solution_page_caching
end
