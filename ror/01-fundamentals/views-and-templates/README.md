# Views and Templates Guide

## Objective
Master ERB templates, view helpers, and template organization in Rails.

## ERB Basics

### Output Variables
```erb
<!-- Output a variable -->
<h1><%= @post.title %></h1>

<!-- Output with method chaining -->
<p><%= @post.created_at.strftime("%B %d, %Y") %></p>

<!-- Output safely (escapes HTML) -->
<p><%= sanitize(@post.content) %></p>
```

### Control Flow
```erb
<!-- If/else statements -->
<% if @user.admin? %>
  <p>Welcome, Admin!</p>
<% elsif @user.moderator? %>
  <p>Welcome, Moderator!</p>
<% else %>
  <p>Welcome, User!</p>
<% end %>

<!-- Unless (opposite of if) -->
<% unless @user.logged_in? %>
  <%= link_to 'Login', login_path %>
<% end %>

<!-- Inline conditionals -->
<p class="<%= 'featured' if @post.featured? %>"><%= @post.title %></p>
```

### Iterating Over Collections
```erb
<!-- Loop through arrays/collections -->
<ul>
  <% @posts.each do |post| %>
    <li>
      <%= link_to post.title, post_path(post) %>
      <p><%= truncate(post.content, length: 100) %></p>
    </li>
  <% end %>
</ul>

<!-- Using index -->
<% @items.each_with_index do |item, index| %>
  <p><%= index + 1 %>. <%= item.name %></p>
<% end %>

<!-- Loop with local variables -->
<% @posts.each do |post| %>
  <%= render 'post_card', post: post %>
<% end %>
```

## View Helpers

### Link Helpers
```erb
<!-- Link to action -->
<%= link_to 'Show', post_path(@post) %>
<%= link_to 'Edit', edit_post_path(@post) %>
<%= link_to 'Delete', post_path(@post), method: :delete, data: { confirm: 'Sure?' } %>

<!-- Link with custom text/class -->
<%= link_to @post.title, post_path(@post), class: 'post-link' %>

<!-- Link with body content -->
<%= link_to post_path(@post) do %>
  <strong><%= @post.title %></strong>
<% end %>

<!-- Button link -->
<%= button_to 'Delete', post_path(@post), method: :delete %>
```

### Form Helpers
```erb
<!-- Form for a model -->
<%= form_with(model: @post, local: true) do |form| %>
  <!-- Text input -->
  <%= form.label :title %>
  <%= form.text_field :title, placeholder: 'Post title' %>
  
  <!-- Text area -->
  <%= form.label :content %>
  <%= form.text_area :content, rows: 10 %>
  
  <!-- Select dropdown -->
  <%= form.label :category %>
  <%= form.select :category, ['Tech', 'Life', 'Travel'] %>
  
  <!-- Checkbox -->
  <%= form.label :featured %>
  <%= form.check_box :featured %>
  
  <!-- Submit button -->
  <%= form.submit 'Create Post' %>
<% end %>

<!-- Form for search (no model) -->
<%= form_with url: search_path, method: :get, local: true do |form| %>
  <%= form.text_field :q, placeholder: 'Search...' %>
  <%= form.submit 'Search' %>
<% end %>
```

### Text Helpers
```erb
<!-- Truncate long text -->
<p><%= truncate(@post.content, length: 100) %></p>

<!-- Capitalize -->
<p><%= @post.status.capitalize %></p>

<!-- Pluralize -->
<p><%= pluralize(@comments.count, 'comment') %></p>
<!-- Output: "3 comments" or "1 comment" -->

<!-- Number formatting -->
<p>Price: <%= number_to_currency(@product.price) %></p>
<p>Stock: <%= number_with_delimiter(@product.stock) %></p>

<!-- Strip tags (remove HTML) -->
<p><%= strip_tags(@post.content) %></p>

<!-- Word wrap -->
<p><%= word_wrap(@long_text, line_width: 80) %></p>
```

### Date/Time Helpers
```erb
<!-- Format date -->
<p><%= @post.created_at.strftime("%A, %B %d, %Y") %></p>

<!-- Time ago -->
<p>Posted <%= time_ago_in_words(@post.created_at) %> ago</p>

<!-- Distance of time -->
<p><%= distance_of_time_in_words(@post.created_at, @post.updated_at) %></p>
```

## Partials

### Basic Partial
```erb
<!-- app/views/posts/_post_card.html.erb -->
<div class="post-card">
  <h3><%= link_to post.title, post_path(post) %></h3>
  <p><%= truncate(post.content, length: 100) %></p>
  <p class="meta">By <%= post.author %></p>
</div>
```

### Rendering Partials
```erb
<!-- Render single partial -->
<%= render 'post_card', post: @post %>

<!-- Render partial for each item -->
<%= render 'post_card', collection: @posts, as: :post %>

<!-- Or shorthand (uses collection variable name) -->
<%= render @posts %>
<!-- Automatically looks for _post.html.erb -->

<!-- Render from different directory -->
<%= render 'shared/footer' %>

<!-- Pass multiple variables -->
<%= render 'post_card', post: @post, show_comments: true %>
```

## Layouts

### Default Layout
```erb
<!-- app/views/layouts/application.html.erb -->
<!DOCTYPE html>
<html>
  <head>
    <title>My Blog</title>
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body>
    <%= render 'shared/navbar' %>
    
    <main>
      <% if notice %>
        <div class="alert alert-success"><%= notice %></div>
      <% end %>
      
      <%= yield %>  <!-- Content from controller action goes here -->
    </main>
    
    <%= render 'shared/footer' %>
  </body>
</html>
```

### Custom Layouts
```ruby
# app/controllers/admin_controller.rb
class AdminController < ApplicationController
  layout 'admin'  # Use app/views/layouts/admin.html.erb
end
```

## Form Error Handling

```erb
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

  <div class="field <%= 'field-error' if @post.errors[:title].any? %>">
    <%= form.label :title %>
    <%= form.text_field :title %>
    <% if @post.errors[:title].any? %>
      <span class="error"><%= @post.errors[:title].first %></span>
    <% end %>
  </div>

  <div class="actions">
    <%= form.submit %>
  </div>
<% end %>
```

## View Conventions

```
app/views/
  posts/
    index.html.erb
    show.html.erb
    new.html.erb
    edit.html.erb
    _post.html.erb (partial)
    _form.html.erb (form partial)
  shared/
    _navbar.html.erb
    _footer.html.erb
    _error_messages.html.erb
  layouts/
    application.html.erb
    admin.html.erb
```

## Hands-On Exercise: Build a Complete Blog View

### Task 1: Create the Layout
```erb
<!-- app/views/layouts/application.html.erb -->
<!-- Add a navbar with links to posts index, new post, etc. -->
```

### Task 2: Create List View
```erb
<!-- app/views/posts/index.html.erb -->
<!-- Display all posts using a partial -->
```

### Task 3: Create Detail View
```erb
<!-- app/views/posts/show.html.erb -->
<!-- Show full post with comments -->
```

### Task 4: Create Form Partial
```erb
<!-- app/views/posts/_form.html.erb -->
<!-- Reusable form for new and edit -->
```

### Task 5: Create Error Handling
```erb
<!-- Display validation errors nicely -->
```

## Debugging in Templates

```erb
<!-- Inspect object (for debugging) -->
<%= debug(@post) %>

<!-- Output as JSON -->
<pre><%= @post.inspect %></pre>

<!-- Rails logger -->
<% logger.info "Post: #{@post.inspect}" %>
```

## Performance Tips

```erb
<!-- Use eager loading to prevent N+1 queries -->
<!-- In controller: @posts = Post.includes(:comments).all -->
<% @posts.each do |post| %>
  <%= post.comments.count %>
<% end %>

<!-- Cache partial fragments -->
<% cache post %>
  <%= render 'post_card', post: post %>
<% end %>
```

## Next Steps

- Practice creating layouts with reusable components
- Build a multi-page blog with nested comments
- Study CSS integration and asset pipeline
- Move on to database models and associations

