# API Development - JSON API Standard - Exercises
# Follow JSON:API specification for consistent APIs

class JSONAPIExercise1
  def self.jsonapi_structure
    <<~RUBY
      # JSON:API Specification
      # https://jsonapi.org

      # Standard response structure
      {
        "data": {
          "type": "posts",           # Resource type (plural)
          "id": "1",                 # Resource ID (always string)
          "attributes": {            # Resource attributes
            "title": "Hello World",
            "body": "Content here",
            "createdAt": "2024-01-01T00:00:00Z"
          },
          "relationships": {         # Related resources
            "author": {
              "data": {
                "type": "users",
                "id": "5"
              }
            },
            "comments": {
              "data": [
                { "type": "comments", "id": "1" },
                { "type": "comments", "id": "2" }
              ]
            }
          }
        },
        "included": [               # Related resources
          {
            "type": "users",
            "id": "5",
            "attributes": {
              "name": "John Doe",
              "email": "john@example.com"
            }
          },
          {
            "type": "comments",
            "id": "1",
            "attributes": {
              "body": "Great post!"
            }
          }
        ]
      }
    RUBY
  end

  def self.jsonapi_errors
    <<~RUBY
      # Error responses in JSON:API
      {
        "errors": [
          {
            "status": "400",
            "code": "INVALID_TITLE",
            "title": "Bad Request",
            "detail": "Title must be present",
            "source": {
              "pointer": "/data/attributes/title"
            }
          },
          {
            "status": "400",
            "code": "INVALID_BODY",
            "title": "Bad Request",
            "detail": "Body is too short",
            "source": {
              "pointer": "/data/attributes/body"
            }
          }
        ]
      }
    RUBY
  end
end

class JSONAPIExercise2
  def self.jsonapi_rails_gem
    <<~RUBY
      # Gemfile
      gem 'jsonapi-rails'  # or 'fast_jsonapi'

      # app/serializers/post_serializer.rb
      class PostSerializer
        include FastJsonapi::ObjectSerializer

        attributes :title, :body, :published_at

        has_one :user, serializer: UserSerializer
        has_many :comments, serializer: CommentSerializer
      end

      class UserSerializer
        include FastJsonapi::ObjectSerializer
        attributes :name, :email
      end

      class CommentSerializer
        include FastJsonapi::ObjectSerializer
        attributes :body, :created_at
      end

      # Controller
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.all
          render json: PostSerializer.new(@posts)
        end

        def create
          @post = Post.new(post_params)
          if @post.save
            render json: PostSerializer.new(@post), status: :created
          else
            render json: { errors: format_errors(@post) }, status: :unprocessable_entity
          end
        end

        private

        def format_errors(model)
          model.errors.messages.map do |attribute, messages|
            {
              status: "400",
              code: attribute.upcase,
              detail: messages.join(", ")
            }
          end
        end
      end
    RUBY
  end

  def self.jsonapi_sparse_fieldsets
    <<~RUBY
      # JSON:API Sparse Fieldsets
      # Client requests only needed fields

      # Request:
      # GET /api/v1/posts?fields[posts]=title,body&fields[users]=name

      # Response includes only:
      {
        "data": {
          "type": "posts",
          "id": "1",
          "attributes": {
            "title": "Hello",
            "body": "Content"
            # other fields omitted
          }
        },
        "included": [
          {
            "type": "users",
            "id": "5",
            "attributes": {
              "name": "John"
              # email omitted
            }
          }
        ]
      }

      # Implementing in Rails
      class PostSerializer
        def attributes(*)
          fields = context[:fields] || default_fields
          super.slice(*fields)
        end

        private

        def default_fields
          [:title, :body, :published_at]
        end
      end
    RUBY
  end
end

class JSONAPIExercise3
  def self.jsonapi_pagination
    <<~RUBY
      # JSON:API Pagination
      {
        "data": [ /* resources */ ],
        "links": {
          "self": "/api/v1/posts?page[number]=1&page[size]=10",
          "first": "/api/v1/posts?page[number]=1&page[size]=10",
          "next": "/api/v1/posts?page[number]=2&page[size]=10",
          "last": "/api/v1/posts?page[number]=100&page[size]=10"
        },
        "meta": {
          "total-count": 1000,
          "total-pages": 100
        }
      }

      # Implementing
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.page(params[:page][:number])
                      .per(params[:page][:size] || 10)

          options = {
            meta: {
              total_count: Post.count,
              total_pages: Post.page(1).per(10).total_pages
            }
          }

          render json: PostSerializer.new(@posts, options)
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_jsonapi_structure
  puts JSONAPIExercise1.jsonapi_structure
end

def solution_jsonapi_errors
  puts JSONAPIExercise1.jsonapi_errors
end

if __FILE__ == $0
  puts "===== JSON:API EXERCISES ====="
  solution_jsonapi_structure
end
