# Front-end Integration - Bootstrap Integration - Exercises
# Master Bootstrap styling and responsive design in Rails

class BootstrapIntegrationExercise1
  def self.bootstrap_setup
    <<~RUBY
      # Gemfile
      gem 'bootstrap', '~> 5.1.3'
      gem 'sassc-rails', '>= 2.1.2'

      # app/assets/stylesheets/application.scss
      @import "bootstrap";

      # app/views/layouts/application.html.erb
      <!DOCTYPE html>
      <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <%= csrf_meta_tags %>
          <%= csp_meta_tag %>

          <%= stylesheet_link_tag 'application', media: 'all' %>
          <%= javascript_pack_tag 'application' %>
        </head>

        <body>
          <%= render 'shared/navbar' %>
          
          <div class="container">
            <%= render 'shared/flash_messages' %>
            <%= yield %>
          </div>

          <%= render 'shared/footer' %>
        </body>
      </html>
    RUBY
  end

  def self.bootstrap_navbar
    <<~RUBY
      <!-- app/views/shared/_navbar.html.erb -->
      <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
        <div class="container-fluid">
          <%= link_to 'MyApp', root_path, class: 'navbar-brand' %>
          
          <button class="navbar-toggler" type="button" data-bs-toggle="collapse" 
                  data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
          </button>

          <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav ms-auto">
              <li class="nav-item">
                <%= link_to 'Home', root_path, class: 'nav-link' %>
              </li>
              <li class="nav-item">
                <%= link_to 'Posts', posts_path, class: 'nav-link' %>
              </li>
              <% if user_signed_in? %>
                <li class="nav-item dropdown">
                  <a class="nav-link dropdown-toggle" href="#" id="userDropdown" 
                     role="button" data-bs-toggle="dropdown">
                    <%= current_user.name %>
                  </a>
                  <ul class="dropdown-menu dropdown-menu-end">
                    <li><%= link_to 'Profile', user_path(current_user), 
                          class: 'dropdown-item' %></li>
                    <li><%= link_to 'Sign Out', sign_out_path, method: :delete, 
                          class: 'dropdown-item' %></li>
                  </ul>
                </li>
              <% else %>
                <li class="nav-item">
                  <%= link_to 'Sign In', sign_in_path, class: 'nav-link' %>
                </li>
              <% end %>
            </ul>
          </div>
        </div>
      </nav>
    RUBY
  end
end

class BootstrapIntegrationExercise2
  def self.responsive_grid
    <<~RUBY
      <!-- Responsive grid layout -->
      <div class="container-fluid">
        <div class="row">
          <!-- Sidebar on large screens -->
          <div class="col-lg-3 col-md-4">
            <div class="card">
              <div class="card-body">
                <h5 class="card-title">Filters</h5>
                <form>
                  <div class="mb-3">
                    <label class="form-label">Category</label>
                    <select class="form-select" name="category">
                      <option>All</option>
                      <option>News</option>
                      <option>Updates</option>
                    </select>
                  </div>

                  <div class="form-check">
                    <input class="form-check-input" type="checkbox" name="featured">
                    <label class="form-check-label">Featured Only</label>
                  </div>

                  <button class="btn btn-primary w-100 mt-3">Filter</button>
                </form>
              </div>
            </div>
          </div>

          <!-- Main content -->
          <div class="col-lg-9 col-md-8">
            <div class="row">
              <% @posts.each do |post| %>
                <div class="col-sm-6 col-lg-4 mb-4">
                  <div class="card h-100">
                    <div class="card-body">
                      <h5 class="card-title"><%= post.title %></h5>
                      <p class="card-text"><%= truncate(post.body, length: 100) %></p>
                      <%= link_to 'Read More', post_path(post), 
                          class: 'btn btn-outline-primary btn-sm' %>
                    </div>
                  </div>
                </div>
              <% end %>
            </div>
          </div>
        </div>
      </div>

      <!-- Responsive breakpoints:
        xs: < 576px (mobile)
        sm: >= 576px (small tablet)
        md: >= 768px (tablet)
        lg: >= 992px (large screen)
        xl: >= 1200px (desktop)
        xxl: >= 1400px (large desktop)
      -->
    RUBY
  end

  def self.bootstrap_forms
    <<~RUBY
      <!-- app/views/posts/_form.html.erb -->
      <%= form_with model: @post, local: true do |f| %>
        <% if @post.errors.any? %>
          <div class="alert alert-danger" role="alert">
            <h4 class="alert-heading">
              <%= pluralize(@post.errors.count, 'error') %> prohibited this post:
            </h4>
            <ul class="mb-0">
              <% @post.errors.full_messages.each do |message| %>
                <li><%= message %></li>
              <% end %>
            </ul>
          </div>
        <% end %>

        <div class="mb-3">
          <%= f.label :title, class: 'form-label' %>
          <%= f.text_field :title, class: 'form-control', 
              placeholder: 'Enter post title' %>
          <small class="form-text text-muted">Max 100 characters</small>
        </div>

        <div class="mb-3">
          <%= f.label :body, class: 'form-label' %>
          <%= f.text_area :body, class: 'form-control', rows: 6,
              placeholder: 'Enter post content' %>
        </div>

        <div class="mb-3">
          <%= f.label :category, class: 'form-label' %>
          <%= f.select :category, 
              ['News', 'Update', 'Announcement'],
              { prompt: 'Select category' },
              { class: 'form-select' } %>
        </div>

        <div class="form-check mb-3">
          <%= f.check_box :published, { class: 'form-check-input' } %>
          <%= f.label :published, 'Publish now', class: 'form-check-label' %>
        </div>

        <div class="d-grid gap-2 d-sm-flex justify-content-sm-end">
          <%= f.submit 'Save Post', class: 'btn btn-primary' %>
          <%= link_to 'Cancel', posts_path, class: 'btn btn-outline-secondary' %>
        </div>
      <% end %>
    RUBY
  end
end

# Solution Functions
def solution_bootstrap_setup
  puts BootstrapIntegrationExercise1.bootstrap_setup
end

def solution_responsive_grid
  puts BootstrapIntegrationExercise2.responsive_grid
end

if __FILE__ == $0
  puts "===== BOOTSTRAP INTEGRATION EXERCISES ====="
  solution_bootstrap_setup
end
