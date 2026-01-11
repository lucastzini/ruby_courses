# API Development with Rails

## Objective
Build scalable JSON APIs following REST principles.

## RESTful API Basics

### HTTP Methods and Actions
```
GET    /posts              # List all posts (index)
GET    /posts/1            # Get single post (show)
POST   /posts              # Create new post (create)
PATCH  /posts/1            # Update post (update)
DELETE /posts/1            # Delete post (destroy)
```

### JSON Response Structure
```json
{
  "data": {
    "id": 1,
    "type": "post",
    "attributes": {
      "title": "Hello Rails",
      "content": "Learning Rails API"
    },
    "relationships": {
      "author": {
        "data": { "id": 1, "type": "user" }
      }
    }
  }
}
```

## Building a JSON API

### Basic Controller
```ruby
# app/controllers/api/v1/posts_controller.rb
module Api
  module V1
    class PostsController < ApplicationController
      before_action :set_post, only: [:show, :update, :destroy]
      
      def index
        @posts = Post.all
        render json: @posts
      end
      
      def show
        render json: @post
      end
      
      def create
        @post = Post.new(post_params)
        
        if @post.save
          render json: @post, status: :created
        else
          render json: { errors: @post.errors }, status: :unprocessable_entity
        end
      end
      
      def update
        if @post.update(post_params)
          render json: @post
        else
          render json: { errors: @post.errors }, status: :unprocessable_entity
        end
      end
      
      def destroy
        @post.destroy
        head :no_content
      end
      
      private
      
      def set_post
        @post = Post.find(params[:id])
      end
      
      def post_params
        params.require(:post).permit(:title, :content)
      end
    end
  end
end
```

### Serializers with ActiveModelSerializers

```ruby
# Gemfile
gem 'active_model_serializers'

# app/serializers/post_serializer.rb
class PostSerializer < ActiveModel::Serializer
  attributes :id, :title, :content, :created_at
  
  belongs_to :user
  has_many :comments
  
  attribute :author_name do
    object.user.name
  end
end

# app/serializers/user_serializer.rb
class UserSerializer < ActiveModel::Serializer
  attributes :id, :name, :email
  has_many :posts
end

# In controller
def show
  @post = Post.find(params[:id])
  render json: @post  # Uses PostSerializer automatically
end
```

## API Authentication

### Token-Based Authentication
```ruby
# app/models/user.rb
class User < ApplicationRecord
  has_secure_password
  
  def generate_auth_token
    token = SecureRandom.hex(32)
    update(auth_token: token, token_expires_at: 24.hours.from_now)
    token
  end
end

# app/controllers/api/v1/auth_controller.rb
class Api::V1::AuthController < ApplicationController
  def login
    user = User.find_by(email: params[:email])
    
    if user&.authenticate(params[:password])
      token = user.generate_auth_token
      render json: { token: token }
    else
      render json: { error: 'Invalid credentials' }, status: :unauthorized
    end
  end
end

# app/controllers/api/v1/posts_controller.rb
class Api::V1::PostsController < ApplicationController
  before_action :authenticate_api_user!
  
  private
  
  def authenticate_api_user!
    token = request.headers['Authorization']&.split(' ')&.last
    
    @current_user = User.find_by(auth_token: token)
    render json: { error: 'Unauthorized' }, status: :unauthorized unless @current_user
  end
end
```

## API Versioning

### URL Versioning
```ruby
# config/routes.rb
namespace :api do
  namespace :v1 do
    resources :posts
  end
  
  namespace :v2 do
    resources :posts
  end
end

# app/controllers/api/v1/posts_controller.rb
# V1 implementation

# app/controllers/api/v2/posts_controller.rb
# V2 implementation with changes
```

### Accept Header Versioning
```ruby
# config/routes.rb
scope constraints: ApiVersionConstraint.new(1) do
  resources :posts
end

# lib/api_version_constraint.rb
class ApiVersionConstraint
  def initialize(version)
    @version = version
  end
  
  def matches?(request)
    request.headers['Accept'].include?("version=#{@version}")
  end
end

# Client request
# Accept: application/json; version=1
```

## Error Handling

```ruby
# app/controllers/api/v1/posts_controller.rb
class Api::V1::PostsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActionController::ParameterMissing, with: :handle_missing_params
  
  def show
    @post = Post.find(params[:id])
    render json: @post
  end
  
  private
  
  def handle_not_found
    render json: { error: 'Post not found' }, status: :not_found
  end
  
  def handle_missing_params(exception)
    render json: { error: exception.message }, status: :bad_request
  end
end
```

## Rate Limiting

```ruby
# Gemfile
gem 'rack-attack'

# config/initializers/rack_attack.rb
Rack::Attack.throttle('api/ip', limit: 100, period: 1.hour) do |req|
  req.remote_ip if req.path.start_with?('/api')
end
```

## CORS Configuration

```ruby
# Gemfile
gem 'rack-cors'

# config/initializers/cors.rb
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins 'localhost:3001', 'example.com'
    resource '*', headers: :any, methods: [:get, :post, :put, :patch, :delete]
  end
end
```

## Complete API Example

```ruby
# app/controllers/api/v1/posts_controller.rb
module Api
  module V1
    class PostsController < ApplicationController
      before_action :authenticate_token!, except: [:index, :show]
      before_action :set_post, only: [:show, :update, :destroy]
      
      # GET /api/v1/posts
      def index
        @posts = Post.published.includes(:user)
        render json: @posts, status: :ok
      end
      
      # GET /api/v1/posts/:id
      def show
        render json: @post, status: :ok
      end
      
      # POST /api/v1/posts
      def create
        @post = @current_user.posts.build(post_params)
        
        if @post.save
          render json: @post, status: :created, location: @post
        else
          render json: { errors: @post.errors }, status: :unprocessable_entity
        end
      end
      
      # PATCH /api/v1/posts/:id
      def update
        if @post.user == @current_user && @post.update(post_params)
          render json: @post, status: :ok
        else
          render json: { errors: @post.errors }, status: :unprocessable_entity
        end
      end
      
      # DELETE /api/v1/posts/:id
      def destroy
        if @post.user == @current_user
          @post.destroy
          head :no_content
        else
          head :forbidden
        end
      end
      
      private
      
      def set_post
        @post = Post.find(params[:id])
      end
      
      def post_params
        params.require(:post).permit(:title, :content)
      end
      
      def authenticate_token!
        token = request.headers['Authorization']&.split(' ')&.last
        
        @current_user = User.find_by(api_token: token) if token
        head :unauthorized unless @current_user
      end
    end
  end
end
```

## Testing API Endpoints

```ruby
# spec/requests/api/v1/posts_spec.rb
describe 'POST /api/v1/posts' do
  let(:user) { create(:user) }
  let(:token) { user.api_token }
  
  it 'creates a post' do
    post '/api/v1/posts',
      params: { post: attributes_for(:post) },
      headers: { 'Authorization' => "Bearer #{token}" }
    
    expect(response).to have_http_status(:created)
    expect(json_response['title']).to eq('New Post')
  end
end
```

## Next Steps

- Implement API documentation with Swagger
- Add GraphQL for flexible queries
- Set up API monitoring and analytics
- Learn about caching for API responses

