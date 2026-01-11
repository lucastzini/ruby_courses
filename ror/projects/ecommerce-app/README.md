# E-Commerce Platform - Advanced Capstone Project

## Project Overview

Build a complete e-commerce platform with products, shopping cart, orders, and payments. This advanced project integrates all concepts from Phases 1-8.

## Features to Implement

### Core Features
- [x] Product catalog with categories and variants
- [x] Shopping cart (session-based)
- [x] Order management
- [x] Payment processing (Stripe integration)
- [x] User accounts and order history
- [x] Inventory management

### Advanced Features
- [ ] Wishlist functionality
- [ ] Product reviews and ratings
- [ ] Discount codes and promotions
- [ ] Email notifications
- [ ] Admin dashboard
- [ ] Analytics and reporting
- [ ] Real-time inventory updates
- [ ] Recommendation engine

## Tech Stack

```ruby
# Gemfile
gem 'rails', '~> 7.0'
gem 'devise'
gem 'pundit'
gem 'stripe'
gem 'pagy'
gem 'ransack'
gem 'rspec-rails'
gem 'aws-sdk-s3'
gem 'bullet'
gem 'sidekiq'
gem 'redis'
```

## Database Schema

```
users
├── id
├── email
├── encrypted_password
├── first_name
├── last_name
├── address
├── phone
├── stripe_customer_id
└── timestamps

products
├── id
├── name
├── description
├── price
├── cost
├── sku
├── inventory_count
├── category_id
└── timestamps

categories
├── id
├── name
├── slug
├── description
└── timestamps

product_variants
├── id
├── product_id
├── color
├── size
├── inventory_count
└── timestamps

carts (session-based or database)
├── id
├── user_id
├── session_id
├── total
└── timestamps

cart_items
├── id
├── cart_id
├── product_id
├── variant_id
├── quantity
├── price
└── timestamps

orders
├── id
├── user_id
├── total
├── status (pending, processing, shipped, delivered)
├── stripe_payment_id
└── timestamps

order_items
├── id
├── order_id
├── product_id
├── quantity
├── price
└── timestamps

reviews
├── id
├── product_id
├── user_id
├── rating
├── content
└── timestamps
```

## Key Models

```ruby
# app/models/product.rb
class Product < ApplicationRecord
  belongs_to :category
  has_many :variants, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many_attached :images
  
  validates :name, :price, :sku, presence: true
  validates :price, numericality: { greater_than: 0 }
  
  scope :active, -> { where(active: true) }
  scope :by_category, ->(id) { where(category_id: id) }
  scope :search, ->(query) { where('name ILIKE ?', "%#{query}%") }
  
  def average_rating
    reviews.average(:rating).round(2)
  end
end

# app/models/order.rb
class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items
  
  enum status: { pending: 0, processing: 1, shipped: 2, delivered: 3 }
  
  validates :total, presence: true
  
  scope :recent, -> { order(created_at: :desc) }
  
  def create_from_cart(cart)
    transaction do
      cart.items.each do |item|
        order_items.create(
          product_id: item.product_id,
          quantity: item.quantity,
          price: item.product.price
        )
      end
      update(total: calculate_total)
    end
  end
  
  private
  
  def calculate_total
    order_items.sum { |item| item.price * item.quantity }
  end
end

# app/models/cart.rb
class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items
  
  def add_item(product, quantity = 1)
    item = cart_items.find_or_create_by(product_id: product.id)
    item.update(quantity: item.quantity + quantity)
    update_total
  end
  
  def remove_item(product)
    cart_items.find_by(product_id: product.id)&.destroy
    update_total
  end
  
  def total_price
    cart_items.sum { |item| item.product.price * item.quantity }
  end
  
  private
  
  def update_total
    update(total: total_price)
  end
end
```

## Controllers

```ruby
# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  def index
    @q = Product.active.ransack(params[:q])
    @products = @q.result.page(params[:page])
  end
  
  def show
    @product = Product.find(params[:id])
    @reviews = @product.reviews.recent
    @review = Review.new
  end
end

# app/controllers/carts_controller.rb
class CartsController < ApplicationController
  def show
    @cart = current_cart
  end
  
  def add_item
    product = Product.find(params[:product_id])
    current_cart.add_item(product, params[:quantity].to_i)
    redirect_to cart_path, notice: 'Added to cart'
  end
  
  def remove_item
    product = Product.find(params[:product_id])
    current_cart.remove_item(product)
    redirect_to cart_path, notice: 'Removed from cart'
  end
  
  private
  
  def current_cart
    if user_signed_in?
      current_user.cart ||= current_user.build_cart
    else
      session[:cart_id] ||= Cart.create.id
      Cart.find(session[:cart_id])
    end
  end
end

# app/controllers/orders_controller.rb
class OrdersController < ApplicationController
  before_action :authenticate_user!
  
  def index
    @orders = current_user.orders.recent
  end
  
  def show
    @order = current_user.orders.find(params[:id])
  end
  
  def create
    cart = current_user.cart
    order = current_user.orders.build
    order.create_from_cart(cart)
    
    charge_card(order)
    cart.destroy
    
    redirect_to order_path(order), notice: 'Order created'
  end
  
  private
  
  def charge_card(order)
    charge = Stripe::Charge.create(
      amount: (order.total * 100).to_i,
      currency: 'usd',
      source: params[:stripeToken],
      description: "Order #{order.id}"
    )
    
    order.update(stripe_payment_id: charge.id, status: :processing)
  end
end
```

## Views Example

```erb
<!-- app/views/products/index.html.erb -->
<h1>Products</h1>

<%= search_form_for @q do |f| %>
  <%= f.text_field :name_cont, placeholder: 'Search products...' %>
  <%= f.submit 'Search' %>
<% end %>

<div class="products-grid">
  <% @products.each do |product| %>
    <div class="product-card">
      <% if product.images.attached? %>
        <%= image_tag product.images.first, alt: product.name %>
      <% end %>
      
      <h3><%= link_to product.name, product_path(product) %></h3>
      <p class="price"><%= number_to_currency(product.price) %></p>
      <p class="rating">
        <%= render 'rating_stars', rating: product.average_rating %>
      </p>
      
      <%= form_with url: cart_items_path, local: true do |f| %>
        <%= f.hidden_field :product_id, value: product.id %>
        <%= f.number_field :quantity, value: 1, min: 1 %>
        <%= f.submit 'Add to Cart' %>
      <% end %>
    </div>
  <% end %>
</div>

<%= pagy_nav(@pagy) %>
```

## Payment Processing

```ruby
# app/controllers/orders_controller.rb
def create
  cart = current_user.cart
  order = current_user.orders.build(order_params)
  order.create_from_cart(cart)
  
  ProcessPaymentJob.perform_later(order.id, params[:stripeToken])
  
  redirect_to orders_path, notice: 'Processing payment...'
end

# app/jobs/process_payment_job.rb
class ProcessPaymentJob < ApplicationJob
  queue_as :default
  
  def perform(order_id, token)
    order = Order.find(order_id)
    
    begin
      charge = Stripe::Charge.create(
        amount: (order.total * 100).to_i,
        currency: 'usd',
        source: token,
        description: "Order #{order.id}",
        receipt_email: order.user.email
      )
      
      order.update(stripe_payment_id: charge.id, status: :processing)
      OrderMailer.confirmation(order).deliver_later
      
    rescue Stripe::CardError => e
      order.update(status: :failed)
      OrderMailer.failed(order).deliver_later
    end
  end
end
```

## Admin Dashboard

```ruby
# app/controllers/admin/orders_controller.rb
module Admin
  class OrdersController < ApplicationController
    before_action :authorize_admin!
    
    def index
      @orders = Order.recent.page(params[:page])
      @pending_count = Order.pending.count
      @revenue = Order.sum(:total)
    end
    
    def update
      order = Order.find(params[:id])
      order.update(status: params[:status])
      redirect_to admin_orders_path, notice: 'Order updated'
    end
  end
end
```

## Testing

```ruby
# spec/models/product_spec.rb
describe Product do
  let(:product) { create(:product) }
  
  it { should belong_to(:category) }
  it { should have_many(:variants) }
  
  it 'validates presence of name' do
    product = build(:product, name: nil)
    expect(product).not_to be_valid
  end
end

# spec/features/user_purchases_product_spec.rb
feature 'User purchases a product' do
  scenario 'with valid payment' do
    product = create(:product, price: 29.99)
    user = create(:user)
    sign_in user
    
    visit product_path(product)
    fill_in 'Quantity', with: 2
    click_button 'Add to Cart'
    
    visit cart_path
    expect(page).to have_content '$59.98'
    
    click_button 'Checkout'
    fill_in 'Card number', with: '4242 4242 4242 4242'
    click_button 'Pay'
    
    expect(page).to have_content 'Order confirmed'
  end
end
```

## Deployment Checklist

- [ ] Set up PostgreSQL for production
- [ ] Configure Stripe live keys
- [ ] Set up S3 for image storage
- [ ] Configure email service
- [ ] Set up background job processor (Sidekiq)
- [ ] Implement error tracking (Sentry)
- [ ] Set up monitoring (New Relic)
- [ ] Configure CDN for images
- [ ] Set up automated backups
- [ ] Create admin user

## Extension Ideas

1. **Inventory Sync** - Real-time inventory across devices
2. **Affiliate Program** - Referral links and commissions
3. **Subscription Orders** - Recurring billing
4. **Gift Cards** - Digital gift card system
5. **Auction System** - Bid-based purchasing
6. **Mobile App** - Native iOS/Android apps
7. **Multi-currency** - International support
8. **Analytics** - Sales dashboard and reports
9. **Marketplace** - Multi-vendor support
10. **Social Selling** - Integration with social platforms

## Expected Timeline

- Basic implementation: 4-6 weeks
- With payment integration: 5-7 weeks
- Production-ready: 8-10 weeks

## Key Learnings

This project reinforces:
- Complex associations and data modeling
- Transaction handling for data consistency
- External API integration (Stripe)
- Payment security and PCI compliance
- Real-time inventory management
- Admin interfaces and authorization
- Background job processing
- Image handling and storage

## Next Steps

- Add inventory tracking
- Implement discount/coupon system
- Create admin reporting dashboard
- Deploy to production
- Set up monitoring and alerting

