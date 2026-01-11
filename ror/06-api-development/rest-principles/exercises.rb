# API Development - REST Principles - Exercises
# Master RESTful API design patterns

class RESTExercise1
  def self.rest_fundamentals
    <<~RUBY
      # REST = Representational State Transfer
      # Uses HTTP verbs for operations on resources

      # HTTP Verbs
      # GET    - Retrieve resource (safe, idempotent)
      # POST   - Create new resource
      # PUT    - Replace entire resource (idempotent)
      # PATCH  - Partial update (idempotent)
      # DELETE - Remove resource (idempotent)
      # HEAD   - Like GET but no body

      # Resource naming - Use nouns, not verbs
      # GOOD:
      # GET    /api/posts
      # POST   /api/posts
      # GET    /api/posts/:id
      # PATCH  /api/posts/:id
      # DELETE /api/posts/:id

      # BAD:
      # GET    /api/getPosts
      # POST   /api/createPost
      # GET    /api/fetchPost/:id
      # DELETE /api/removePost/:id

      # Status codes
      # 2xx Success
      # 200 OK              - Request successful
      # 201 Created         - Resource created
      # 204 No Content      - Successful with no content
      #
      # 4xx Client Error
      # 400 Bad Request     - Invalid request
      # 401 Unauthorized    - Authentication required
      # 403 Forbidden       - No permission
      # 404 Not Found       - Resource not found
      #
      # 5xx Server Error
      # 500 Internal Server Error
      # 503 Service Unavailable
    RUBY
  end

  def self.rest_resource_controller
    <<~RUBY
      # config/routes.rb
      namespace :api do
        namespace :v1 do
          resources :posts
        end
      end

      # Routes generated:
      # GET    /api/v1/posts             -> index
      # POST   /api/v1/posts             -> create
      # GET    /api/v1/posts/:id         -> show
      # PATCH  /api/v1/posts/:id         -> update
      # PUT    /api/v1/posts/:id         -> update
      # DELETE /api/v1/posts/:id         -> destroy

      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.all
          render json: @posts
        end

        def create
          @post = Post.new(post_params)
          if @post.save
            render json: @post, status: :created
          else
            render json: { errors: @post.errors }, status: :unprocessable_entity
          end
        end

        def show
          @post = Post.find(params[:id])
          render json: @post
        end

        def update
          @post = Post.find(params[:id])
          if @post.update(post_params)
            render json: @post
          else
            render json: { errors: @post.errors }, status: :unprocessable_entity
          end
        end

        def destroy
          @post = Post.find(params[:id])
          @post.destroy
          head :no_content
        end

        private

        def post_params
          params.require(:post).permit(:title, :body)
        end
      end
    RUBY
  end
end

class RESTExercise2
  def self.content_negotiation
    <<~RUBY
      # Server can respond in multiple formats
      # Client specifies via Accept header

      class Api::V1::PostsController < ApplicationController
        def show
          @post = Post.find(params[:id])
          respond_to do |format|
            format.json { render json: @post }
            format.xml  { render xml: @post }
            format.csv  { render csv: @post }
          end
        end
      end

      # Client requests:
      # curl -H "Accept: application/json" /api/v1/posts/1
      # curl -H "Accept: application/xml" /api/v1/posts/1
      # curl -H "Accept: text/csv" /api/v1/posts/1

      # Or use file extension:
      # GET /api/v1/posts/1.json
      # GET /api/v1/posts/1.xml

      # Render specific formats
      render :show, format: :json
      send_file "file.csv", type: "text/csv"
    RUBY
  end

  def self.pagination_filtering
    <<~RUBY
      # Pagination - Don't return all records
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.page(params[:page]).per(params[:per_page] || 20)
          render json: @posts
        end
      end

      # Response with pagination
      # GET /api/v1/posts?page=1&per_page=50

      # Filtering
      class Api::V1::PostsController < ApplicationController
        def index
          @posts = Post.all
          @posts = @posts.where(status: params[:status]) if params[:status]
          @posts = @posts.where('title LIKE ?', "%#{params[:q]}%") if params[:q]
          @posts = @posts.where(user_id: params[:user_id]) if params[:user_id]

          render json: @posts
        end
      end

      # Usage:
      # GET /api/v1/posts?status=published&q=ruby&page=1
    RUBY
  end
end

class RESTExercise3
  def self.nested_rest_resources
    <<~RUBY
      # config/routes.rb
      namespace :api do
        namespace :v1 do
          resources :posts do
            resources :comments, only: [:index, :create, :destroy]
          end
        end
      end

      # Routes:
      # GET    /api/v1/posts/:post_id/comments
      # POST   /api/v1/posts/:post_id/comments
      # DELETE /api/v1/posts/:post_id/comments/:id

      class Api::V1::CommentsController < ApplicationController
        before_action :set_post

        def index
          @comments = @post.comments
          render json: @comments
        end

        def create
          @comment = @post.comments.build(comment_params)
          if @comment.save
            render json: @comment, status: :created
          else
            render json: { errors: @comment.errors }, status: :unprocessable_entity
          end
        end

        def destroy
          @comment = @post.comments.find(params[:id])
          @comment.destroy
          head :no_content
        end

        private

        def set_post
          @post = Post.find(params[:post_id])
        end

        def comment_params
          params.require(:comment).permit(:body)
        end
      end
    RUBY
  end

  def self.rest_best_practices
    <<~RUBY
      # Best practices for REST

      # 1. Use proper HTTP methods
      # - GET for retrieval (safe, cacheable)
      # - POST for creation
      # - PATCH for updates
      # - DELETE for removal

      # 2. Use status codes correctly
      # - 201 Created for POST that creates
      # - 204 No Content for DELETE
      # - 400 Bad Request for invalid input

      # 3. Return consistent JSON structure
      {
        "data": { /* resource */ },
        "meta": { /* pagination, timing */ },
        "errors": [ /* if any */ ]
      }

      # 4. Versionings
      # /api/v1/ for breaking changes
      # /api/v2/ for new major version

      # 5. Use authentication
      # Authorization: Bearer token

      # 6. Document API
      # Use tools like Swagger/OpenAPI

      # 7. Rate limiting
      # X-RateLimit-Limit header
      # X-RateLimit-Remaining header
      # X-RateLimit-Reset header

      # 8. HATEOAS (optional)
      # Include links in response
      {
        "id": 1,
        "title": "Post",
        "_links": {
          "self": { "href": "/api/v1/posts/1" },
          "collection": { "href": "/api/v1/posts" }
        }
      }
    RUBY
  end
end

# Solution Functions
def solution_rest_basics
  puts RESTExercise1.rest_fundamentals
end

def solution_rest_controller
  puts RESTExercise1.rest_resource_controller
end

if __FILE__ == $0
  puts "===== REST EXERCISES ====="
  solution_rest_basics
end
