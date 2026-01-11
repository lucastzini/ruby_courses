# API Development - API Versioning - Exercises
# Master managing multiple API versions

class APIVersioningExercise1
  def self.url_based_versioning
    <<~RUBY
      # Version in URL path (most common)
      # config/routes.rb
      namespace :api do
        namespace :v1 do
          resources :posts
        end
        namespace :v2 do
          resources :posts
        end
      end

      # Routes generated:
      # GET /api/v1/posts
      # GET /api/v2/posts

      # Controllers
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.all
          render json: PostV1Serializer.new(@posts)
        end
      end

      class Api::V2::PostsController < ApplicationController
        def index
          @posts = Post.all
          render json: PostV2Serializer.new(@posts)
        end
      end

      # Different serializers for each version
      class PostV1Serializer
        # V1 response format
      end

      class PostV2Serializer
        # V2 response format (maybe added fields)
      end
    RUBY
  end

  def self.header_based_versioning
    <<~RUBY
      # Version via Accept header (more REST-compliant)
      # config/routes.rb
      resources :posts

      # Client request
      # curl -H "Accept: application/vnd.myapp.v1+json" https://api.example.com/posts
      # curl -H "Accept: application/vnd.myapp.v2+json" https://api.example.com/posts

      # app/controllers/api/posts_controller.rb
      class Api::PostsController < ApplicationController
        def index
          @posts = Post.all
          render json: @posts, serializer: get_serializer
        end

        private

        def get_serializer
          case api_version
          when 1
            PostV1Serializer
          when 2
            PostV2Serializer
          else
            PostV2Serializer  # default to latest
          end
        end

        def api_version
          version = request.headers['Accept']&.match(/v(\d+)/)
          version ? version[1].to_i : 2
        end
      end

      # Or use Versionist gem
      # gem 'versionist'
    RUBY
  end

  def self.query_parameter_versioning
    <<~RUBY
      # Version as query parameter
      # GET /api/posts?version=1
      # GET /api/posts?version=2

      class Api::PostsController < ApplicationController
        def index
          @posts = Post.all
          version = params[:version].to_i
          render json: @posts, serializer: get_serializer(version)
        end

        private

        def get_serializer(version)
          case version
          when 1 then PostV1Serializer
          when 2 then PostV2Serializer
          else PostV2Serializer
          end
        end
      end
    RUBY
  end
end

class APIVersioningExercise2
  def self.backward_compatibility
    <<~RUBY
      # Handle breaking changes gracefully
      class Api::V1::PostsController < ApplicationController
        def show
          @post = Post.find(params[:id])
          # V1 format
          render json: {
            id: @post.id,
            title: @post.title,
            body: @post.body,
            # Note: missing fields added in V2
          }
        end
      end

      class Api::V2::PostsController < ApplicationController
        def show
          @post = Post.find(params[:id])
          # V2 format with new fields
          render json: {
            id: @post.id,
            title: @post.title,
            body: @post.body,
            excerpt: @post.excerpt,    # New in V2
            tags: @post.tags,          # New in V2
            published_at: @post.published_at  # New in V2
          }
        end
      end

      # Deprecation headers
      class Api::V1::PostsController < ApplicationController
        after_action :set_deprecation_header

        def set_deprecation_header
          response.headers['Deprecation'] = 'true'
          response.headers['Sunset'] = 1.year.from_now.httpdate
          response.headers['Link'] = '</api/v2/posts>; rel="successor-version"'
        end
      end
    RUBY
  end

  def self.versioning_strategy
    <<~RUBY
      # When to create new version:
      # - Removing fields
      # - Changing field types
      # - Changing response structure
      # - Removing endpoints

      # When NOT to create new version (backward compatible):
      # - Adding new optional fields
      # - Adding new endpoints
      # - Deprecating (keeping old working)

      # Good practice timeline:
      # v1 - Released and stable
      # v1 - Add new optional field (still v1)
      # v2 - Released with structural changes
      # v1 - Set deprecation header, 1 year sunset
      # v2 - Add new optional field (still v2)
      # v1 - Shut down after sunset date
    RUBY
  end
end

class APIVersioningExercise3
  def self.shared_code_between_versions
    <<~RUBY
      # Share common code between versions
      class Api::BaseController < ApplicationController
        def authenticate_api_user!
          @current_user = User.find_by_api_token(request.headers['Authorization'])
          render json: { error: 'Unauthorized' }, status: :unauthorized unless @current_user
        end

        def paginate(relation)
          relation.page(params[:page]).per(params[:per_page] || 20)
        end

        def render_errors(model)
          render json: {
            errors: model.errors.messages
          }, status: :unprocessable_entity
        end
      end

      class Api::V1::PostsController < Api::BaseController
        before_action :authenticate_api_user!

        def index
          @posts = paginate(Post.all)
          render json: @posts, serializer: PostV1Serializer
        end
      end

      class Api::V2::PostsController < Api::BaseController
        before_action :authenticate_api_user!

        def index
          @posts = paginate(Post.all)
          render json: @posts, serializer: PostV2Serializer
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_url_versioning
  puts APIVersioningExercise1.url_based_versioning
end

def solution_backward_compatibility
  puts APIVersioningExercise2.backward_compatibility
end

if __FILE__ == $0
  puts "===== API VERSIONING EXERCISES ====="
  solution_url_versioning
end
