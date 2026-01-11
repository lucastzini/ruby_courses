# Form Handling and Validations

## Objective
Master form creation, parameter handling, and comprehensive data validation.

## Rails Form Helpers

### Basic Form with form_with

```erb
<!-- app/views/posts/_form.html.erb -->
<%= form_with(model: @post, local: true) do |form| %>
  <% if @post.errors.any? %>
    <div id="error_explanation">
      <h2><%= pluralize(@post.errors.count, "error") %> prohibited this post:</h2>
      <ul>
        <% @post.errors.full_messages.each do |message| %>
          <li><%= message %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div class="form-group">
    <%= form.label :title %>
    <%= form.text_field :title, class: 'form-control' %>
  </div>

  <div class="form-group">
    <%= form.label :content %>
    <%= form.text_area :content, class: 'form-control', rows: 10 %>
  </div>

  <div class="form-group">
    <%= form.label :published %>
    <%= form.check_box :published %>
  </div>

  <div class="form-group">
    <%= form.submit class: 'btn btn-primary' %>
  </div>
<% end %>
```

### Form Field Types

```erb
<!-- Text inputs -->
<%= form.text_field :name %>
<%= form.email_field :email %>
<%= form.password_field :password %>
<%= form.number_field :age %>
<%= form.telephone_field :phone %>
<%= form.url_field :website %>

<!-- Text areas -->
<%= form.text_area :description, rows: 10 %>

<!-- Date/Time inputs -->
<%= form.date_field :birth_date %>
<%= form.time_field :start_time %>
<%= form.datetime_select :published_at %>

<!-- Select dropdown -->
<%= form.select :category, ['Tech', 'Life', 'Travel'] %>
<%= form.select :user_id, User.all.collect { |u| [u.name, u.id] } %>

<!-- Checkbox -->
<%= form.check_box :subscribe %>

<!-- Radio buttons -->
<%= form.radio_button :status, 'draft' %>
<%= form.radio_button :status, 'published' %>

<!-- File upload -->
<%= form.file_field :avatar %>

<!-- Checkboxes for associations -->
<%= form.collection_check_boxes :category_ids, Category.all, :id, :name %>

<!-- Select for associations -->
<%= form.collection_select :user_id, User.all, :id, :name %>
```

### Field with Errors

```erb
<div class="form-group <%= 'has-error' if @post.errors[:title].any? %>">
  <%= form.label :title %>
  <%= form.text_field :title, class: 'form-control' %>
  <% if @post.errors[:title].any? %>
    <span class="help-block">
      <%= @post.errors[:title].join(', ') %>
    </span>
  <% end %>
</div>
```

## Strong Parameters

### Basic Strong Parameters

```ruby
# app/controllers/posts_controller.rb
class PostsController < ApplicationController
  def create
    @post = Post.new(post_params)
    
    if @post.save
      redirect_to @post, notice: 'Post created!'
    else
      render :new
    end
  end
  
  private
  
  def post_params
    params.require(:post).permit(:title, :content, :published)
  end
end
```

### Advanced Strong Parameters

```ruby
class PostsController < ApplicationController
  def create
    @post = Post.new(post_params)
    @post.save
  end
  
  private
  
  def post_params
    params.require(:post).permit(
      :title,
      :content,
      :published,
      category_ids: [],           # Array of IDs
      tags_attributes: [          # Nested attributes
        :id,
        :name,
        :_destroy
      ]
    )
  end
end
```

### Nested Attributes

```ruby
# app/models/post.rb
class Post < ApplicationRecord
  has_many :tags
  accepts_nested_attributes_for :tags, allow_destroy: true
end

# Form with nested fields
<%= form_with(model: @post, local: true) do |form| %>
  <%= form.text_field :title %>
  
  <%= form.fields_for :tags do |tag_form| %>
    <%= tag_form.text_field :name %>
    <%= tag_form.check_box :_destroy %>
  <% end %>
  
  <%= form.submit %>
<% end %>
```

## Comprehensive Validations

### Built-in Validators

```ruby
class User < ApplicationRecord
  # Presence: attribute must have a value
  validates :name, presence: true
  validates :email, presence: { message: 'can\'t be blank' }
  
  # Length: validate string/array length
  validates :password, length: { minimum: 8, maximum: 20 }
  validates :username, length: { is: 10 }
  
  # Format: validate against regex
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, format: { with: /\A\d{3}-\d{3}-\d{4}\z/ }
  
  # Uniqueness: must be unique in database
  validates :email, uniqueness: true
  validates :username, uniqueness: { case_sensitive: false }
  validates :code, uniqueness: { scope: :user_id }
  
  # Inclusion: must be in list
  validates :role, inclusion: { in: ['admin', 'user', 'moderator'] }
  
  # Exclusion: must not be in list
  validates :username, exclusion: { in: ['admin', 'root', 'system'] }
  
  # Numericality: must be a number
  validates :age, numericality: { greater_than_or_equal_to: 18 }
  validates :rating, numericality: { greater_than: 0, less_than_or_equal_to: 5 }
  validates :count, numericality: { only_integer: true }
  
  # Allow nil
  validates :bio, length: { minimum: 10 }, allow_nil: true
  
  # Conditional validation
  validates :phone, presence: true, if: :phone_required?
  validates :fax, presence: true, unless: :has_mobile?
  
  private
  
  def phone_required?
    contact_method == 'phone'
  end
  
  def has_mobile?
    mobile.present?
  end
end
```

### Custom Validators

```ruby
# app/validators/email_validator.rb
class EmailValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    unless value =~ /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i
      record.errors.add(attribute, (options[:message] || "is not a valid email"))
    end
  end
end

# Use in model
class User < ApplicationRecord
  validates :email, email: true
end

# Or custom validation method
class Post < ApplicationRecord
  validate :title_should_not_be_spam
  
  private
  
  def title_should_not_be_spam
    if title.include?('FREE!!!')
      errors.add(:title, 'contains spam')
    end
  end
end
```

### Cross-Model Validation

```ruby
class Event < ApplicationRecord
  validate :end_time_after_start_time
  validate :speakers_available
  
  private
  
  def end_time_after_start_time
    return if end_time.blank? || start_time.blank?
    
    if end_time <= start_time
      errors.add(:end_time, 'must be after start time')
    end
  end
  
  def speakers_available
    speakers.each do |speaker|
      unless speaker.available_on?(start_time)
        errors.add(:speakers, "#{speaker.name} is not available")
      end
    end
  end
end
```

## Handling Validation Errors

```ruby
# In controller
def create
  @post = Post.new(post_params)
  
  unless @post.save
    @post.errors.each do |error|
      puts error.full_message
    end
    render :new
  end
end

# Check for specific errors
def create
  @post = Post.new(post_params)
  
  if @post.save
    redirect_to @post
  else
    if @post.errors[:title].any?
      flash[:alert] = 'Title is required'
    end
    render :new
  end
end

# In view
<% if @post.errors.any? %>
  <div id="error_explanation" class="alert alert-danger">
    <h4><%= pluralize(@post.errors.count, 'error') %></h4>
    <ul>
      <% @post.errors.full_messages.each do |msg| %>
        <li><%= msg %></li>
      <% end %>
    </ul>
  </div>
<% end %>
```

## File Upload Handling

```ruby
class User < ApplicationRecord
  has_one_attached :avatar
  
  validates :avatar, presence: true
  validate :avatar_size_validation
  
  private
  
  def avatar_size_validation
    if avatar.attached? && avatar.byte_size > 1.megabyte
      errors.add(:avatar, 'must be less than 1MB')
    end
  end
end

# Form
<%= form_with(model: @user, local: true) do |form| %>
  <%= form.file_field :avatar %>
  <%= form.submit %>
<% end %>

# Display
<% if @user.avatar.attached? %>
  <%= image_tag @user.avatar %>
<% end %>
```

## Hands-On Exercise: User Registration Form

### Requirements
1. Create a User model with validations for:
   - Name (presence, length 2-50)
   - Email (presence, format, uniqueness)
   - Password (presence, minimum 8 characters)
   - Age (presence, minimum 18)
   - Terms acceptance (must be true)

2. Create a registration form with:
   - Error messages for invalid fields
   - Password confirmation
   - Terms checkbox
   - Client-side validation (HTML5)

3. Implement in controller:
   - Strong parameters filtering
   - Error handling and display
   - Redirect on success

## Next Steps

- Add JavaScript for client-side validation
- Implement AJAX form submission
- Create custom validators for business logic
- Learn about model callbacks

