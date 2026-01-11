# API Development - Serializers - Exercises
# Master converting models to JSON with serializers

class SerializersExercise1
  def self.active_model_serializers
    <<~RUBY
      # Gemfile
      gem 'active_model_serializers'

      # Generate serializer
      rails generate serializer Post

      # app/serializers/post_serializer.rb
      class PostSerializer < ActiveModel::Serializer
        attributes :id, :title, :body, :published_at

        has_one :user
        has_many :comments

        attribute :excerpt do
          object.body[0..100]
        end

        attribute :comment_count do
          object.comments.count
        end
      end

      # app/serializers/user_serializer.rb
      class UserSerializer < ActiveModel::Serializer
        attributes :id, :name, :email
      end

      class CommentSerializer < ActiveModel::Serializer
        attributes :id, :body, :created_at
      end

      # In controller
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.all
          render json: @posts
          # Automatically uses PostSerializer
        end

        def show
          @post = Post.find(params[:id])
          render json: @post, serializer: PostSerializer
        end
      end
    RUBY
  end

  def self.fast_jsonapi
    <<~RUBY
      # Gemfile
      gem 'fast_jsonapi'

      # app/serializers/post_serializer.rb
      class PostSerializer
        include FastJsonapi::ObjectSerializer

        # Attributes
        attributes :title, :body, :published_at

        # Relationships
        has_one :user
        has_many :comments

        # Computed attributes
        attribute :excerpt do |object|
          object.body[0..100]
        end

        # Cache serialization
        cache_options enabled: true, cache_length: 12.hours
      end

      # Usage
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.all
          render json: PostSerializer.new(@posts).serializable_hash
        end

        def show
          @post = Post.find(params[:id])
          render json: PostSerializer.new(@post).serializable_hash
        end
      end

      # With options
      render json: PostSerializer.new(
        @posts,
        { include: [:user, :comments] }
      ).serializable_hash
    RUBY
  end
end

class SerializersExercise2
  def self.custom_serialization
    <<~RUBY
      # Custom serialization logic
      class PostSerializer < ActiveModel::Serializer
        attributes :id, :title, :body, :published_at

        has_one :user, serializer: AuthorSerializer
        has_many :comments, serializer: CommentSerializer

        # Conditional attributes
        attribute :admin_notes, if: :is_admin?

        def is_admin?
          scope.present? && scope.admin?
        end

        # Custom attribute values
        attribute :published do |object|
          object.published_at.present?
        end

        # Computed association
        has_many :top_comments do
          object.comments.limit(3)
        end

        # Relationships with extra options
        has_many :tags do
          link(:related) { api_post_tags_path(object) }
        end
      end

      # In controller, pass scope for authorization
      def show
        @post = Post.find(params[:id])
        render json: @post, serializer: PostSerializer, scope: current_user
      end
    RUBY
  end

  def self.nested_serializers
    <<~RUBY
      # Deep nesting
      class AuthorSerializer < ActiveModel::Serializer
        attributes :id, :name, :email

        has_many :posts do
          object.posts.limit(5)
        end
      end

      class PostSerializer < ActiveModel::Serializer
        attributes :id, :title, :body

        has_one :user, serializer: AuthorSerializer
        has_many :comments, serializer: CommentWithRepliesSerializer
      end

      class CommentWithRepliesSerializer < ActiveModel::Serializer
        attributes :id, :body

        has_many :replies, serializer: CommentWithRepliesSerializer
      end

      # This creates recursive structure for replies
      # Be careful with depth to avoid performance issues
    RUBY
  end
end

class SerializersExercise3
  def self.serializer_performance
    <<~RUBY
      # Eager load associations
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.includes(:user, :comments).all
          render json: @posts
        end
      end

      # Use only attribute instead of serializers
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.select(:id, :title, :body)
          render json: @posts
        end
      end

      # Limit associations
      class PostSerializer < ActiveModel::Serializer
        attributes :id, :title, :body

        has_one :user
        has_many :comments, only: [:id, :body], include: false
      end

      # Cache serialization
      class PostSerializer < ActiveModel::Serializer
        cache_options enabled: true, cache_length: 12.hours

        attributes :id, :title, :body
      end

      # N+1 prevention
      def index
        @posts = Post.all
        render json: @posts, include: [:user, :comments]
      end
    RUBY
  end

  def self.error_serialization
    <<~RUBY
      # Serialize error responses consistently
      class Api::ErrorSerializer
        def initialize(errors, status = 400)
          @errors = errors
          @status = status
        end

        def as_json(options = {})
          {
            errors: format_errors
          }
        end

        private

        def format_errors
          case @errors
          when ActiveModel::Errors
            @errors.messages.map do |field, messages|
              {
                field: field,
                messages: messages
              }
            end
          when String
            [{ message: @errors }]
          else
            [{ message: 'An error occurred' }]
          end
        end
      end

      # Usage
      class Api::V1::PostsController < ApplicationController
        def create
          @post = Post.new(post_params)
          if @post.save
            render json: @post
          else
            render json: Api::ErrorSerializer.new(@post.errors),
                   status: :unprocessable_entity
          end
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_ams
  puts SerializersExercise1.active_model_serializers
end

def solution_custom_serialization
  puts SerializersExercise2.custom_serialization
end

if __FILE__ == $0
  puts "===== SERIALIZERS EXERCISES ====="
  solution_ams
end
