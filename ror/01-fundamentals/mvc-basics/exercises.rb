# MVC Basics - Exercises
# Master the Model-View-Controller architecture

class MVCBasicsExercise1
  def self.mvc_flow
    {
      "User Request" => "http://localhost:3000/articles/1",
      "Router" => "config/routes.rb → finds ArticlesController#show",
      "Controller" => "app/controllers/articles_controller.rb → loads data",
      "Model" => "app/models/article.rb → Article.find(1)",
      "View" => "app/views/articles/show.html.erb → renders HTML",
      "Response" => "HTML sent to browser"
    }
  end

  def self.model_example
    <<~RUBY
      class Article < ApplicationRecord
        validates :title, presence: true
        validates :content, presence: true, length: { minimum: 10 }

        def preview
          content.truncate(100)
        end

        def published?
          published_at.present? && published_at <= Time.now
        end
      end
    RUBY
  end

  def self.controller_example
    <<~RUBY
      class ArticlesController < ApplicationController
        def index
          @articles = Article.all
        end

        def show
          @article = Article.find(params[:id])
        end

        def new
          @article = Article.new
        end

        def create
          @article = Article.new(article_params)
          if @article.save
            redirect_to @article, notice: 'Article created'
          else
            render :new
          end
        end

        private

        def article_params
          params.require(:article).permit(:title, :content, :published)
        end
      end
    RUBY
  end

  def self.view_example
    <<~ERB
      <h1><%= @article.title %></h1>
      
      <div class="content">
        <%= simple_format(@article.content) %>
      </div>

      <% if @article.published? %>
        <p class="badge">Published</p>
      <% else %>
        <p class="badge">Draft</p>
      <% end %>

      <p>
        <%= link_to 'Edit', edit_article_path(@article), class: 'btn' %>
        <%= link_to 'Delete', article_path(@article), 
            method: :delete, data: { confirm: 'Sure?' }, class: 'btn btn-danger' %>
      </p>
    ERB
  end
end

class MVCBasicsExercise2
  def self.migrations_and_models
    <<~RUBY
      # 1. Generate model with migration
      rails generate model User name:string email:string password_digest:string

      # 2. Update migration (db/migrate/[timestamp]_create_users.rb)
      create_table :users do |t|
        t.string :name, null: false
        t.string :email, null: false
        t.string :password_digest
        t.timestamps
      end

      # 3. Run migration
      rails db:migrate

      # 4. Create model validations (app/models/user.rb)
      class User < ApplicationRecord
        validates :name, presence: true
        validates :email, presence: true, uniqueness: true
        validates :password_digest, presence: true
      end
    RUBY
  end

  def self.controller_crud_actions
    <<~RUBY
      class UsersController < ApplicationController
        # List all users
        def index
          @users = User.all
        end

        # Show single user
        def show
          @user = User.find(params[:id])
        end

        # Form for new user
        def new
          @user = User.new
        end

        # Create user from form
        def create
          @user = User.new(user_params)
          if @user.save
            redirect_to @user, notice: 'User created'
          else
            render :new, status: :unprocessable_entity
          end
        end

        # Form for editing user
        def edit
          @user = User.find(params[:id])
        end

        # Update user
        def update
          @user = User.find(params[:id])
          if @user.update(user_params)
            redirect_to @user, notice: 'User updated'
          else
            render :edit, status: :unprocessable_entity
          end
        end

        # Delete user
        def destroy
          @user = User.find(params[:id])
          @user.destroy
          redirect_to users_url, notice: 'User deleted'
        end

        private

        def user_params
          params.require(:user).permit(:name, :email, :password)
        end
      end
    RUBY
  end

  def self.form_partial
    <<~ERB
      <!-- app/views/users/_form.html.erb -->
      <%= form_with(model: @user, local: true) do |f| %>
        <% if @user.errors.any? %>
          <div id="error_explanation">
            <h2><%= pluralize(@user.errors.count, "error") %></h2>
            <ul>
              <% @user.errors.full_messages.each do |msg| %>
                <li><%= msg %></li>
              <% end %>
            </ul>
          </div>
        <% end %>

        <div class="field">
          <%= f.label :name %>
          <%= f.text_field :name %>
        </div>

        <div class="field">
          <%= f.label :email %>
          <%= f.email_field :email %>
        </div>

        <div class="field">
          <%= f.label :password %>
          <%= f.password_field :password %>
        </div>

        <div class="actions">
          <%= f.submit %>
        </div>
      <% end %>
    ERB
  end
end

class MVCBasicsExercise3
  def self.associations_models
    <<~RUBY
      # One-to-Many: User has many Posts
      class User < ApplicationRecord
        has_many :posts, dependent: :destroy
        validates :email, presence: true, uniqueness: true
      end

      # Post belongs to User
      class Post < ApplicationRecord
        belongs_to :user
        has_many :comments, dependent: :destroy
        validates :title, presence: true
        validates :user_id, presence: true
      end

      # Comment belongs to Post and User
      class Comment < ApplicationRecord
        belongs_to :post
        belongs_to :user
        validates :content, presence: true
      end

      # Usage in Rails console:
      # user = User.first
      # user.posts  # All posts by user
      # post = Post.first
      # post.user   # The user who wrote post
      # post.comments  # All comments on post
    RUBY
  end

  def self.controller_with_associations
    <<~RUBY
      class PostsController < ApplicationController
        def index
          @posts = Post.includes(:user, :comments)
        end

        def show
          @post = Post.find(params[:id])
          @comments = @post.comments.includes(:user)
        end

        def create
          @post = current_user.posts.build(post_params)
          if @post.save
            redirect_to @post, notice: 'Post created'
          else
            render :new
          end
        end

        private

        def post_params
          params.require(:post).permit(:title, :content)
        end
      end
    RUBY
  end

  def self.view_with_associations
    <<~ERB
      <h1><%= @post.title %></h1>
      <p>By <%= link_to @post.user.name, user_path(@post.user) %></p>

      <div class="comments">
        <h3>Comments (<%= @comments.count %>)</h3>
        <% @comments.each do |comment| %>
          <div class="comment">
            <strong><%= comment.user.name %></strong>
            <p><%= comment.content %></p>
          </div>
        <% end %>
      </div>
    ERB
  end
end

class MVCBasicsExercise4
  def self.scopes_and_queries
    <<~RUBY
      class Post < ApplicationRecord
        scope :published, -> { where(published: true) }
        scope :recent, -> { order(created_at: :desc) }
        scope :by_user, ->(user_id) { where(user_id: user_id) }

        def self.search(query)
          where("title LIKE ? OR content LIKE ?", "%#{query}%", "%#{query}%")
        end

        def self.this_week
          where(created_at: 1.week.ago..)
        end
      end

      # Usage:
      Post.published                    # Only published posts
      Post.recent                       # Ordered by newest first
      Post.published.recent             # Chained scopes
      Post.by_user(current_user.id)     # Posts by specific user
      Post.search("rails")              # Search posts
      Post.this_week                    # Posts from this week
    RUBY
  end

  def self.complex_queries
    <<~RUBY
      # Count posts per user
      Post.group(:user_id).count

      # Posts with most comments
      Post.left_joins(:comments)
          .group(:id)
          .order('COUNT(comments.id) DESC')

      # Users with active posts
      User.joins(:posts)
          .where(posts: { published: true })
          .distinct

      # Find by multiple conditions
      Post.where(published: true, user_id: 1, created_at: 1.month.ago..)
    RUBY
  end
end

class MVCBasicsExercise5
  def self.before_action_filters
    <<~RUBY
      class PostsController < ApplicationController
        before_action :authenticate_user!, except: [:index, :show]
        before_action :set_post, only: [:show, :edit, :update, :destroy]
        before_action :authorize_user!, only: [:edit, :update, :destroy]

        def show
          # @post already set by before_action
        end

        def edit
          # User authorization already checked
        end

        private

        def set_post
          @post = Post.find(params[:id])
        end

        def authorize_user!
          redirect_to root_path unless @post.user == current_user
        end
      end
    RUBY
  end

  def self.devise_authentication
    <<~RUBY
      # app/models/user.rb
      class User < ApplicationRecord
        devise :database_authenticatable, :registerable,
               :recoverable, :rememberable, :validatable
      end

      # app/controllers/posts_controller.rb
      class PostsController < ApplicationController
        before_action :authenticate_user!

        def create
          @post = current_user.posts.build(post_params)
          # current_user is available from Devise
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_mvc_flow
  puts "MVC Request Flow:"
  MVCBasicsExercise1.mvc_flow.each do |step, description|
    puts "#{step}: #{description}"
  end
end

def solution_crud
  puts MVCBasicsExercise2.controller_crud_actions
end

def solution_associations
  puts MVCBasicsExercise3.associations_models
end

def solution_scopes
  puts MVCBasicsExercise4.scopes_and_queries
end

if __FILE__ == $0
  puts "===== MVC BASICS EXERCISES ====="
  solution_mvc_flow
end
