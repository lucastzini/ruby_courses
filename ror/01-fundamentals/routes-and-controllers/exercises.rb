# Routing & Controllers - Exercises
# Master REST routing and controller patterns

class RoutingExercise1
  def self.restful_routes
    <<~RUBY
      # config/routes.rb
      resources :posts

      # Generates 7 routes:
      # GET    /posts              → index
      # GET    /posts/new          → new
      # POST   /posts              → create
      # GET    /posts/:id          → show
      # GET    /posts/:id/edit     → edit
      # PATCH  /posts/:id          → update
      # DELETE /posts/:id          → destroy
    RUBY
  end

  def self.test_routes
    'rails routes'
  end

  def self.rails_console
    [
      'rails c',
      'app.posts_path',
      'app.post_path(1)',
      'app.new_post_path',
      'app.edit_post_path(1)'
    ]
  end
end

class RoutingExercise2
  def self.nested_resources
    <<~RUBY
      # config/routes.rb
      resources :blogs do
        resources :posts do
          resources :comments
        end
      end

      # Generates nested routes:
      # GET    /blogs/:blog_id/posts
      # GET    /blogs/:blog_id/posts/:id
      # POST   /blogs/:blog_id/posts
      # etc.
    RUBY
  end

  def self.nested_controller
    <<~RUBY
      class PostsController < ApplicationController
        def index
          @blog = Blog.find(params[:blog_id])
          @posts = @blog.posts
        end

        def create
          @blog = Blog.find(params[:blog_id])
          @post = @blog.posts.build(post_params)
          if @post.save
            redirect_to [@blog, @post]
          else
            render :new
          end
        end
      end
    RUBY
  end

  def self.nested_view_links
    <<~ERB
      <!-- app/views/blogs/show.html.erb -->
      <h1><%= @blog.title %></h1>

      <ul>
        <% @blog.posts.each do |post| %>
          <li>
            <%= link_to post.title, [@blog, post] %>
            <%= link_to 'Edit', edit_blog_post_path(@blog, post) %>
          </li>
        <% end %>
      </ul>

      <%= link_to 'New Post', new_blog_post_path(@blog) %>
    ERB
  end
end

class RoutingExercise3
  def self.custom_routes
    <<~RUBY
      # config/routes.rb
      resources :posts do
        member do
          patch :publish
          get :stats
        end

        collection do
          get :archived
          post :bulk_delete
        end
      end

      # Member routes (require :id):
      # PATCH  /posts/:id/publish
      # GET    /posts/:id/stats

      # Collection routes (no :id):
      # GET    /posts/archived
      # POST   /posts/bulk_delete
    RUBY
  end

  def self.custom_controller_actions
    <<~RUBY
      class PostsController < ApplicationController
        # Member action
        def publish
          @post = Post.find(params[:id])
          @post.update(published: true, published_at: Time.current)
          redirect_to @post, notice: 'Post published'
        end

        def stats
          @post = Post.find(params[:id])
          @view_count = @post.views.count
          @comment_count = @post.comments.count
        end

        # Collection action
        def archived
          @posts = Post.where(archived: true)
        end

        def bulk_delete
          Post.destroy(params[:post_ids])
          redirect_to posts_path, notice: 'Posts deleted'
        end
      end
    RUBY
  end
end

class RoutingExercise4
  def self.strong_parameters
    <<~RUBY
      class PostsController < ApplicationController
        def create
          @post = Post.new(post_params)
          if @post.save
            redirect_to @post
          else
            render :new
          end
        end

        private

        def post_params
          # Only allow these parameters
          params.require(:post).permit(:title, :content, :published)
        end
      end
    RUBY
  end

  def self.strong_parameters_nested
    <<~RUBY
      class PostsController < ApplicationController
        private

        def post_params
          params.require(:post).permit(
            :title,
            :content,
            category_ids: [],              # Array of IDs
            tags_attributes: [             # Nested attributes
              :id, :name, :_destroy
            ],
            comments_attributes: [
              :id, :content, :_destroy
            ]
          )
        end
      end
    RUBY
  end

  def self.strong_parameters_security
    [
      'Whitelist only permitted parameters',
      'Use require() to ensure key exists',
      'Use permit() for allowed attributes',
      'Prevent mass assignment vulnerabilities',
      'Test with invalid parameters'
    ]
  end
end

class RoutingExercise5
  def self.namespaced_routes
    <<~RUBY
      # config/routes.rb
      namespace :admin do
        resources :users
        resources :posts
        root 'dashboard#index'
      end

      # Generates:
      # /admin/users
      # /admin/posts
      # /admin  (root)

      # Maps to:
      # app/controllers/admin/users_controller.rb
      # app/controllers/admin/posts_controller.rb
      # app/controllers/admin/dashboard_controller.rb
    RUBY
  end

  def self.scoped_routes
    <<~RUBY
      # config/routes.rb
      scope '/api/v1' do
        resources :posts
        resources :comments
      end

      # Generates:
      # /api/v1/posts
      # /api/v1/comments

      # But still maps to:
      # app/controllers/posts_controller.rb
      # app/controllers/comments_controller.rb
    RUBY
  end

  def self.admin_controller
    <<~RUBY
      module Admin
        class UsersController < ApplicationController
          before_action :authenticate_admin!

          def index
            @users = User.all
          end

          def destroy
            @user = User.find(params[:id])
            @user.destroy
            redirect_to admin_users_path
          end
        end
      end
    RUBY
  end
end

class RoutingExercise6
  def self.url_constraints
    <<~RUBY
      # config/routes.rb
      
      # Constraints with regex
      constraints(id: /\d+/) do
        resources :posts
      end

      # Only match numeric IDs
      resources :articles, constraints: { id: /\d+/ }

      # Format constraints
      constraints(format: 'json') do
        resources :api_posts
      end
    RUBY
  end

  def self.custom_constraints
    <<~RUBY
      class AdminConstraint
        def matches?(request)
          user = User.find_by(id: request.session[:user_id])
          user && user.admin?
        end
      end

      # config/routes.rb
      constraints(AdminConstraint.new) do
        resources :admin_posts
      end
    RUBY
  end
end

# Solution Functions
def solution_restful
  puts RoutingExercise1.restful_routes
  puts "\nTest with: #{RoutingExercise1.test_routes}"
end

def solution_nested
  puts RoutingExercise2.nested_resources
  puts "\nController:"
  puts RoutingExercise2.nested_controller
end

def solution_strong_params
  puts RoutingExercise4.strong_parameters
  puts "\nWith nested:"
  puts RoutingExercise4.strong_parameters_nested
end

if __FILE__ == $0
  puts "===== ROUTING EXERCISES ====="
  solution_restful
end
