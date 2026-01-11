# Forms & Validation - Strong Parameters - Exercises
# Master protecting against mass assignment vulnerabilities

class StrongParametersExercise1
  def self.basic_permit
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
          params.require(:post).permit(:title, :body, :category_id)
        end
      end

      # params[:post] = { title: "...", body: "...", category_id: 1 }
      # Only these three attributes are allowed
    RUBY
  end

  def self.permit_all_warning
    <<~RUBY
      class PostsController < ApplicationController
        private

        def post_params
          # DANGEROUS - Don't do this!
          params.require(:post).permit!
          # or
          params[:post]  # Direct access, unfiltered
        end
      end

      # This allows ANY attribute through, including admin fields:
      # - Post.new(params[:post], admin: true)
      # - user_id can be overridden
      # - is_featured can be set
    RUBY
  end
end

class StrongParametersExercise2
  def self.nested_attributes
    <<~RUBY
      class Post < ApplicationRecord
        has_many :comments
        accepts_nested_attributes_for :comments, allow_destroy: true
      end

      class PostsController < ApplicationController
        private

        def post_params
          params.require(:post).permit(:title, :body,
            comments_attributes: [:id, :body, :user_id, :_destroy])
        end
      end

      # Form data includes nested comments:
      # {
      #   post: {
      #     title: "...",
      #     comments_attributes: [
      #       { id: 1, body: "Comment 1" },
      #       { body: "New comment", user_id: 1 }
      #     ]
      #   }
      # }
    RUBY
  end

  def self.array_parameters
    <<~RUBY
      class PostsController < ApplicationController
        private

        def post_params
          params.require(:post).permit(:title, :body, tag_ids: [])
        end
      end

      # Form:
      # <select name="post[tag_ids][]" multiple>
      #   <option value="1">Ruby</option>
      #   <option value="2">Rails</option>
      # </select>

      # Permits multiple values in array
      # { post: { title: "...", tag_ids: [1, 2, 3] } }
    RUBY
  end
end

class StrongParametersExercise3
  def self.conditional_permit
    <<~RUBY
      class UsersController < ApplicationController
        def update
          @user = User.find(params[:id])
          if @user.update(user_params)
            redirect_to @user
          else
            render :edit
          end
        end

        private

        def user_params
          permitted = [:email, :name, :bio]
          
          if current_user.admin?
            permitted += [:role, :verified, :admin]
          end

          params.require(:user).permit(*permitted)
        end
      end

      # Admin can set role and verified status
      # Regular users cannot
    RUBY
  end

  def self.dynamic_permit
    <<~RUBY
      class ProductsController < ApplicationController
        private

        def product_params
          attrs = [:name, :price, :description]

          if params[:product][:type] == 'digital'
            attrs += [:download_url, :license_key]
          elsif params[:product][:type] == 'physical'
            attrs += [:weight, :dimensions, :shipping_cost]
          end

          params.require(:product).permit(*attrs)
        end
      end
    RUBY
  end
end

class StrongParametersExercise4
  def self.json_api_params
    <<~RUBY
      class Api::PostsController < ApplicationController
        def create
          @post = Post.new(post_params)
          if @post.save
            render json: @post, status: :created
          else
            render json: { errors: @post.errors }, status: :unprocessable_entity
          end
        end

        private

        def post_params
          params.require(:post).permit(:title, :body, :published)
        end
      end

      # JSON API receives:
      # { "post": { "title": "...", "body": "..." } }
    RUBY
  end

  def self.validation_and_permit
    <<~RUBY
      class CommentsController < ApplicationController
        def create
          # Only permit allowed params before validation
          @comment = Comment.new(comment_params)

          if @comment.save
            redirect_to @comment.post, notice: "Comment created"
          else
            @post = @comment.post
            render 'posts/show'
          end
        end

        private

        def comment_params
          # Only permit body and author, not post_id
          # (set via association context instead)
          params.require(:comment).permit(:body, :author)
        end
      end

      # Better approach:
      class CommentsController < ApplicationController
        def create
          @post = Post.find(params[:post_id])
          @comment = @post.comments.build(comment_params)

          if @comment.save
            redirect_to @post, notice: "Comment added"
          else
            render 'posts/show'
          end
        end

        private

        def comment_params
          params.require(:comment).permit(:body)
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_basic_permit
  puts StrongParametersExercise1.basic_permit
end

def solution_nested
  puts StrongParametersExercise2.nested_attributes
end

if __FILE__ == $0
  puts "===== STRONG PARAMETERS EXERCISES ====="
  solution_basic_permit
end
