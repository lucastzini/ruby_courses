# Blog Application - Capstone Project

## Project Overview

Build a complete blogging platform with posts, comments, categories, and user management. This project combines all fundamentals learned in Phases 1-6.

## Features to Implement

### Core Features
- [x] User authentication (registration, login, logout)
- [x] Create, read, update, delete posts
- [x] Comments on posts
- [x] Post categories and tags
- [x] User profiles
- [x] Search functionality

### Advanced Features
- [ ] Nested comments (replies to comments)
- [ ] Post drafts and publishing workflow
- [ ] Featured posts
- [ ] Post likes/reactions
- [ ] Comment moderation
- [ ] Email notifications
- [ ] RSS feeds

## Project Setup

```bash
rails new blog_app
cd blog_app

# Add gems
# Gemfile
gem 'devise'
gem 'pundit'
gem 'pagy'  # Pagination
gem 'ransack'  # Search
gem 'rspec-rails'  # Testing

rails generate devise User
rails generate model Post title:string slug:string content:text excerpt:string user:references published:boolean published_at:datetime featured:boolean
rails generate model Category name:string slug:string
rails generate model Tag name:string
rails generate model PostCategory post:references category:references
rails generate model PostTag post:references tag:references
rails generate model Comment content:text user:references post:references parent:references

rails db:migrate
```

## Database Schema

```
users
├── id
├── email (unique)
├── encrypted_password
├── name
├── bio
├── avatar
├── created_at
└── updated_at

posts
├── id
├── title
├── slug (unique)
├── content
├── excerpt
├── user_id (foreign key)
├── published
├── published_at
├── featured
├── created_at
└── updated_at

comments
├── id
├── content
├── user_id (foreign key)
├── post_id (foreign key)
├── parent_id (for nested replies)
├── created_at
└── updated_at

categories
├── id
├── name
├── slug (unique)
└── created_at

tags
├── id
├── name
├── slug (unique)
└── created_at

post_categories (join table)
├── post_id
└── category_id

post_tags (join table)
├── post_id
└── tag_id
```

## Models Implementation

### User Model
```ruby
class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_one_attached :avatar
  
  validates :name, presence: true
  validates :email, uniqueness: true
end
```

### Post Model
```ruby
class Post < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  has_many :post_categories, dependent: :destroy
  has_many :categories, through: :post_categories
  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags
  
  validates :title, presence: true
  validates :content, presence: true
  validates :user_id, presence: true
  
  before_save :generate_slug
  
  scope :published, -> { where(published: true).where('published_at <= ?', Time.current) }
  scope :featured, -> { published.where(featured: true) }
  scope :recent, -> { order(published_at: :desc) }
  scope :by_category, ->(category_id) { joins(:categories).where(categories: { id: category_id }) }
  
  private
  
  def generate_slug
    self.slug = title.parameterize if title.present?
  end
end
```

### Comment Model
```ruby
class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :post
  belongs_to :parent, class_name: 'Comment', optional: true
  has_many :replies, class_name: 'Comment', foreign_key: 'parent_id', dependent: :destroy
  
  validates :content, presence: true
  
  scope :root_comments, -> { where(parent_id: nil) }
end
```

## Controllers Implementation

### PostsController
```ruby
class PostsController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_post, only: [:show, :edit, :update, :destroy]
  before_action :authorize_user!, only: [:edit, :update, :destroy]
  
  def index
    @posts = Post.published.recent
    @posts = @posts.by_category(params[:category_id]) if params[:category_id].present?
    @posts = search_posts(@posts) if params[:q].present?
    @posts = @posts.page(params[:page]).per(10)
  end
  
  def show
    @comment = Comment.new
    @comments = @post.comments.root_comments
  end
  
  def new
    @post = current_user.posts.build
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
    params.require(:post).permit(:title, :content, :excerpt, :published, category_ids: [], tag_ids: [])
  end
  
  def set_post
    @post = Post.find_by!(slug: params[:id])
  end
  
  def authorize_user!
    redirect_to root_path unless @post.user == current_user || current_user.admin?
  end
  
  def search_posts(posts)
    posts.where('title ILIKE ? OR content ILIKE ?', "%#{params[:q]}%", "%#{params[:q]}%")
  end
end
```

## Views

### Posts Index
```erb
<h1>Blog Posts</h1>

<%= form_with url: posts_path, method: :get do |f| %>
  <%= f.text_field :q, placeholder: 'Search posts...' %>
  <%= f.submit 'Search' %>
<% end %>

<div class="posts">
  <% @posts.each do |post| %>
    <%= render 'post_card', post: post %>
  <% end %>
</div>

<%= pagy_nav(@pagy) %>
```

### Post Show
```erb
<article class="post">
  <h1><%= @post.title %></h1>
  <p class="meta">
    By <%= @post.user.name %> • <%= @post.published_at.strftime('%B %d, %Y') %>
  </p>
  
  <div class="content">
    <%= simple_format(@post.content) %>
  </div>
  
  <div class="categories">
    <% @post.categories.each do |category| %>
      <%= link_to category.name, posts_path(category_id: category.id) %>
    <% end %>
  </div>
</article>

<section class="comments">
  <h2>Comments</h2>
  
  <% if user_signed_in? %>
    <%= render 'comments/form', post: @post, comment: @comment %>
  <% else %>
    <p><%= link_to 'Sign in', new_user_session_path %> to comment</p>
  <% end %>
  
  <%= render 'comments/list', comments: @comments %>
</section>
```

## Testing Example

```ruby
# spec/models/post_spec.rb
describe Post do
  let(:user) { create(:user) }
  let(:post) { create(:post, user: user) }
  
  it { should belong_to(:user) }
  it { should have_many(:comments) }
  
  it 'validates presence of title' do
    post = build(:post, title: nil)
    expect(post).not_to be_valid
  end
  
  it 'generates slug from title' do
    post = create(:post, title: 'My Test Post')
    expect(post.slug).to eq('my-test-post')
  end
end

# spec/controllers/posts_controller_spec.rb
describe PostsController do
  let(:user) { create(:user) }
  let(:post) { create(:post, user: user) }
  
  describe 'GET index' do
    it 'returns published posts' do
      create(:post, published: true)
      get :index
      expect(assigns(:posts)).to include(post)
    end
  end
  
  describe 'POST create' do
    context 'with valid params' do
      it 'creates a post' do
        sign_in user
        expect {
          post :create, params: { post: attributes_for(:post) }
        }.to change(Post, :count).by(1)
      end
    end
  end
end
```

## Deployment Considerations

- Use PostgreSQL for production
- Set up Devise email configuration
- Configure image hosting (AWS S3)
- Set up background jobs for notifications
- Add CDN for static assets
- Implement rate limiting for comments

## Extension Ideas

1. **Analytics:** Track post views and engagement
2. **Recommendations:** Suggest related posts
3. **Subscriptions:** Email digest of new posts
4. **Author Pages:** User profiles with their posts
5. **Scheduling:** Auto-publish posts at scheduled times
6. **Webhooks:** Notify external services on new posts
7. **API:** Expose posts via JSON API

## Expected Time

- Basic implementation: 2-3 weeks
- With tests: 3-4 weeks
- Production-ready: 4-6 weeks

## Next Steps

- Add email notifications
- Implement caching for popular posts
- Add WebSocket for real-time comments
- Deploy to production
- Monitor and optimize performance

