# Testing Guide: RSpec and Best Practices

## Objective
Write comprehensive tests for Rails applications using RSpec.

## RSpec Setup

```ruby
# Gemfile
group :test do
  gem 'rspec-rails'
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'capybara'
  gem 'launchy'  # For debugging
end

# Generate RSpec config
rails generate rspec:install

# Run tests
bundle exec rspec
bundle exec rspec spec/models/post_spec.rb
bundle exec rspec spec/models/post_spec.rb:25  # Specific line
```

## Model Specs

```ruby
# spec/models/post_spec.rb
require 'rails_helper'

describe Post do
  # Validations
  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:content) }
    it { is_expected.to validate_uniqueness_of(:slug) }
    it { is_expected.to validate_length_of(:title).is_at_least(3) }
  end
  
  # Associations
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:comments).dependent(:destroy) }
  end
  
  # Scopes
  describe '.published' do
    let(:published_post) { create(:post, published: true) }
    let(:draft_post) { create(:post, published: false) }
    
    it 'returns only published posts' do
      expect(Post.published).to include(published_post)
      expect(Post.published).not_to include(draft_post)
    end
  end
  
  # Methods
  describe '#publish' do
    let(:post) { create(:post, published: false) }
    
    it 'sets published to true' do
      post.publish
      expect(post).to be_published
    end
    
    it 'sets published_at to current time' do
      expect {
        post.publish
      }.to change(post, :published_at)
    end
  end
  
  # Callbacks
  describe 'before_save' do
    it 'generates slug from title' do
      post = build(:post, title: 'My Awesome Post')
      post.save
      expect(post.slug).to eq('my-awesome-post')
    end
  end
end
```

## Controller Specs

```ruby
# spec/controllers/posts_controller_spec.rb
require 'rails_helper'

describe PostsController do
  let(:user) { create(:user) }
  let(:post) { create(:post, user: user) }
  
  describe 'GET index' do
    it 'assigns all posts' do
      get :index
      expect(assigns(:posts)).to eq([post])
    end
    
    it 'renders index template' do
      get :index
      expect(response).to render_template :index
    end
    
    it 'returns http success' do
      get :index
      expect(response).to have_http_status(:success)
    end
  end
  
  describe 'GET show' do
    it 'assigns the post' do
      get :show, params: { id: post }
      expect(assigns(:post)).to eq(post)
    end
  end
  
  describe 'POST create' do
    context 'with valid params' do
      let(:valid_params) { attributes_for(:post) }
      
      it 'creates a post' do
        sign_in user
        expect {
          post :create, params: { post: valid_params }
        }.to change(Post, :count).by(1)
      end
      
      it 'redirects to the created post' do
        sign_in user
        post :create, params: { post: valid_params }
        expect(response).to redirect_to(Post.last)
      end
    end
    
    context 'with invalid params' do
      it 'does not create a post' do
        sign_in user
        expect {
          post :create, params: { post: { title: '' } }
        }.not_to change(Post, :count)
      end
      
      it 're-renders new template' do
        sign_in user
        post :create, params: { post: { title: '' } }
        expect(response).to render_template :new
      end
    end
  end
  
  describe 'PATCH update' do
    context 'by post author' do
      it 'updates the post' do
        sign_in user
        patch :update, params: { id: post, post: { title: 'New Title' } }
        post.reload
        expect(post.title).to eq('New Title')
      end
    end
    
    context 'by non-author' do
      it 'denies access' do
        other_user = create(:user)
        sign_in other_user
        patch :update, params: { id: post, post: { title: 'Hacked' } }
        expect(response).to redirect_to root_path
      end
    end
  end
  
  describe 'DELETE destroy' do
    it 'deletes the post' do
      sign_in user
      expect {
        delete :destroy, params: { id: post }
      }.to change(Post, :count).by(-1)
    end
  end
end
```

## Integration Tests (Feature Specs)

```ruby
# spec/features/user_creates_post_spec.rb
require 'rails_helper'

feature 'User creates a post' do
  scenario 'with valid information' do
    user = create(:user)
    sign_in user
    
    visit new_post_path
    
    fill_in 'Title', with: 'My New Post'
    fill_in 'Content', with: 'This is the content of my post'
    click_button 'Create Post'
    
    expect(current_path).to eq post_path(Post.last)
    expect(page).to have_content 'My New Post'
    expect(page).to have_content 'Post created successfully'
  end
  
  scenario 'with invalid information' do
    user = create(:user)
    sign_in user
    
    visit new_post_path
    click_button 'Create Post'
    
    expect(page).to have_content "Title can't be blank"
    expect(current_path).to eq posts_path
  end
  
  scenario 'viewing published posts' do
    published_post = create(:post, published: true)
    draft_post = create(:post, published: false)
    
    visit posts_path
    
    expect(page).to have_content published_post.title
    expect(page).not_to have_content draft_post.title
  end
end
```

## Request Specs (API Testing)

```ruby
# spec/requests/api/v1/posts_spec.rb
require 'rails_helper'

describe 'Posts API' do
  let(:user) { create(:user) }
  let(:post) { create(:post, user: user) }
  let(:token) { user.generate_api_token }
  
  describe 'GET /api/v1/posts' do
    it 'returns all posts' do
      create_list(:post, 3)
      
      get '/api/v1/posts'
      
      expect(response).to have_http_status(:success)
      expect(json_response.length).to eq(3)
    end
  end
  
  describe 'GET /api/v1/posts/:id' do
    it 'returns a post' do
      get "/api/v1/posts/#{post.id}"
      
      expect(response).to have_http_status(:success)
      expect(json_response['id']).to eq(post.id)
      expect(json_response['title']).to eq(post.title)
    end
  end
  
  describe 'POST /api/v1/posts' do
    context 'with valid params' do
      let(:params) { { post: attributes_for(:post) } }
      
      it 'creates a post' do
        post '/api/v1/posts',
          params: params,
          headers: { 'Authorization' => "Bearer #{token}" }
        
        expect(response).to have_http_status(:created)
        expect(json_response['title']).to eq(params[:post][:title])
      end
    end
    
    context 'without authentication' do
      it 'returns unauthorized' do
        post '/api/v1/posts', params: { post: attributes_for(:post) }
        
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end

# Helper to parse JSON response
def json_response
  JSON.parse(response.body)
end
```

## Factories

```ruby
# spec/factories/users.rb
FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    name { Faker::Name.name }
    password { 'password123' }
    password_confirmation { 'password123' }
  end
  
  trait :admin do
    role { 'admin' }
  end
  
  trait :moderator do
    role { 'moderator' }
  end
end

# spec/factories/posts.rb
FactoryBot.define do
  factory :post do
    title { Faker::Lorem.sentence }
    content { Faker::Lorem.paragraphs.join('\n') }
    user
    published { true }
    published_at { Time.current }
    
    trait :draft do
      published { false }
      published_at { nil }
    end
    
    trait :featured do
      featured { true }
    end
  end
end
```

## Test Helpers

```ruby
# spec/support/auth_helper.rb
module AuthHelper
  def sign_in(user)
    post user_session_path, params: {
      user: { email: user.email, password: user.password }
    }
  end
end

RSpec.configure do |config|
  config.include AuthHelper, type: :controller
end
```

## Running Tests

```bash
# Run all tests
rspec

# Run specific file
rspec spec/models/post_spec.rb

# Run specific test
rspec spec/models/post_spec.rb:15

# Run with coverage
rspec --coverage

# Run only failing tests
rspec --only-failures

# Run with fail-fast
rspec --fail-fast

# Run in parallel (with parallel_tests gem)
bundle exec parallel_test spec/
```

## Test Coverage Goals

- Models: 90%+ coverage
- Controllers: 80%+ coverage
- Features: Critical user flows

## Tips for Better Tests

1. **Use Factories Over Fixtures** - More flexible and readable
2. **Test Behavior, Not Implementation** - Focus on what, not how
3. **One Assertion Per Test** - Keep tests focused
4. **Use Descriptive Names** - Test name should describe what it tests
5. **DRY with Helpers** - Extract common setup into helper methods
6. **Test Edge Cases** - Null, empty, boundary conditions
7. **Mock External Services** - Don't hit real APIs in tests
8. **Keep Tests Fast** - Optimize database access

## Next Steps

- Set up CI/CD with GitHub Actions
- Integrate code coverage reporting
- Add mutation testing
- Learn about performance testing

