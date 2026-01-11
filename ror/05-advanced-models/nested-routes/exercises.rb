# Advanced Models - Nested Routes - Exercises
# Master hierarchical resource routing

class NestedRoutesExercise1
  def self.basic_nested_routes
    <<~RUBY
      # config/routes.rb
      Rails.application.routes.draw do
        resources :posts do
          resources :comments
        end
      end

      # Generated routes:
      # GET    /posts/:post_id/comments
      # GET    /posts/:post_id/comments/new
      # POST   /posts/:post_id/comments
      # GET    /posts/:post_id/comments/:id
      # GET    /posts/:post_id/comments/:id/edit
      # PATCH  /posts/:post_id/comments/:id
      # PUT    /posts/:post_id/comments/:id
      # DELETE /posts/:post_id/comments/:id

      # Plus all POST routes for parent resource

      # Path helpers:
      # post_comments_path(@post)
      # post_comment_path(@post, @comment)
      # new_post_comment_path(@post)
      # edit_post_comment_path(@post, @comment)
    RUBY
  end

  def self.nested_controllers
    <<~RUBY
      # app/controllers/posts_controller.rb
      class PostsController < ApplicationController
        def show
          @post = Post.find(params[:id])
        end
      end

      # app/controllers/comments_controller.rb
      class CommentsController < ApplicationController
        before_action :set_post
        before_action :set_comment, only: [:show, :edit, :update, :destroy]

        def index
          @comments = @post.comments
        end

        def create
          @comment = @post.comments.build(comment_params)
          if @comment.save
            redirect_to @post, notice: "Comment created"
          else
            render :new
          end
        end

        def destroy
          @comment.destroy
          redirect_to @post
        end

        private

        def set_post
          @post = Post.find(params[:post_id])
        end

        def set_comment
          @comment = @post.comments.find(params[:id])
        end

        def comment_params
          params.require(:comment).permit(:body, :author)
        end
      end
    RUBY
  end
end

class NestedRoutesExercise2
  def self.multiple_nesting_levels
    <<~RUBY
      # config/routes.rb
      resources :users do
        resources :posts do
          resources :comments
        end
      end

      # Routes:
      # GET /users/:user_id/posts/:post_id/comments
      # POST /users/:user_id/posts/:post_id/comments
      # GET /users/:user_id/posts/:post_id/comments/:id

      # Path helpers:
      # user_post_comments_path(user, post)
      # user_post_comment_path(user, post, comment)

      # Be careful: deeply nested routes can get complex
      # Limit nesting to 1-2 levels for clarity
    RUBY
  end

  def self.shallow_nesting
    <<~RUBY
      # Shallow nesting avoids deep nesting
      # Use shallow: true to limit nesting
      resources :posts do
        resources :comments, shallow: true
      end

      # Equivalent to:
      resources :posts do
        resources :comments, only: [:index, :new, :create]
      end
      resources :comments, only: [:show, :edit, :update, :destroy]

      # Generated routes:
      # POST   /posts/:post_id/comments         (nested)
      # GET    /posts/:post_id/comments         (nested)
      # GET    /posts/:post_id/comments/new     (nested)
      # GET    /comments/:id                    (shallow)
      # GET    /comments/:id/edit               (shallow)
      # PATCH  /comments/:id                    (shallow)
      # DELETE /comments/:id                    (shallow)

      # Path helpers work the same way
      # This reduces URL length and complexity
    RUBY
  end
end

class NestedRoutesExercise3
  def self.nested_scoping
    <<~RUBY
      # Ensure nested resources belong to parent
      class CommentsController < ApplicationController
        before_action :set_post
        before_action :set_comment, only: [:show, :update, :destroy]

        def index
          # Only show comments for this post
          @comments = @post.comments
        end

        def create
          # Build comment within post context
          @comment = @post.comments.build(comment_params)
          if @comment.save
            redirect_to @post
          else
            render :new
          end
        end

        private

        def set_post
          @post = Post.find(params[:post_id])
        end

        def set_comment
          # Find comment within post (prevents access to others' comments)
          @comment = @post.comments.find(params[:id])
        end

        def comment_params
          params.require(:comment).permit(:body)
        end
      end

      # Authorization happens naturally:
      # - params[:post_id] must exist
      # - Comment must belong to that Post
      # - Trying /posts/1/comments/99 where comment 99 belongs to post 2 -> 404
    RUBY
  end

  def self.optional_nested_routes
    <<~RUBY
      # Sometimes you want both nested and non-nested routes
      resources :comments, only: [:index, :show] do
        resources :replies, shallow: true
      end

      # You can create comments:
      # POST /comments                 (direct)
      # POST /comments/:comment_id/replies  (nested)

      # Or use singular resources:
      resource :profile do
        resource :picture
      end

      # Generated routes:
      # GET    /profile
      # GET    /profile/edit
      # GET    /profile/picture
      # PATCH  /profile/picture
    RUBY
  end
end

class NestedRoutesExercise4
  def self.member_collection_routes
    <<~RUBY
      # Add custom routes to nested resources
      resources :posts do
        resources :comments do
          member do
            post :approve
            post :spam
          end

          collection do
            delete :spam  # Delete all spam comments
          end
        end
      end

      # Routes:
      # POST /posts/:post_id/comments/:id/approve
      # POST /posts/:post_id/comments/:id/spam
      # DELETE /posts/:post_id/comments/spam

      # Path helpers:
      approve_post_comment_path(@post, @comment)
      post_comment_spam_path(@post, @comment)
      post_comments_spam_path(@post)
    RUBY
  end
end

# Solution Functions
def solution_basic_nested
  puts NestedRoutesExercise1.basic_nested_routes
end

def solution_shallow
  puts NestedRoutesExercise2.shallow_nesting
end

if __FILE__ == $0
  puts "===== NESTED ROUTES EXERCISES ====="
  solution_basic_nested
end
