# Views & Templates - Exercises
# Master ERB, partials, helpers, and layouts

class ViewsExercise1
  def self.erb_basics
    <<~ERB
      <!-- Display variable -->
      <h1><%= @post.title %></h1>

      <!-- Execute code without output -->
      <% @posts.each do |post| %>
        <p><%= post.title %></p>
      <% end %>

      <!-- Conditional -->
      <% if @post.published? %>
        <span class="badge">Published</span>
      <% end %>

      <!-- Unless -->
      <% unless @post.published? %>
        <span class="badge">Draft</span>
      <% end %>

      <!-- Safe navigation and default -->
      <%= @user&.name || 'Guest' %>

      <!-- Comment -->
      <%# This comment won't display %>
    ERB
  end

  def self.form_helpers
    <<~ERB
      <%= form_with(model: @post, local: true) do |f| %>
        <div class="field">
          <%= f.label :title %>
          <%= f.text_field :title, placeholder: 'Enter title' %>
        </div>

        <div class="field">
          <%= f.label :content %>
          <%= f.text_area :content, rows: 10 %>
        </div>

        <div class="field">
          <%= f.label :published %>
          <%= f.check_box :published %>
        </div>

        <div class="field">
          <%= f.label :status %>
          <%= f.select :status, ['draft', 'published', 'archived'] %>
        </div>

        <div class="field">
          <%= f.label :tags %>
          <%= f.text_field :tags, placeholder: 'Comma separated' %>
        </div>

        <div class="actions">
          <%= f.submit 'Save' %>
        </div>
      <% end %>
    ERB
  end

  def self.error_handling
    <<~ERB
      <% if @post.errors.any? %>
        <div id="error_explanation">
          <h2><%= pluralize(@post.errors.count, "error") %> prohibited this post:</h2>
          <ul>
            <% @post.errors.full_messages.each do |msg| %>
              <li><%= msg %></li>
            <% end %>
          </ul>
        </div>
      <% end %>
    ERB
  end
end

class ViewsExercise2
  def self.link_helpers
    <<~ERB
      <!-- Simple link -->
      <%= link_to 'Home', root_path %>

      <!-- Link with parameter -->
      <%= link_to 'Show', post_path(@post) %>
      <%= link_to 'Show', post_path(@post.id) %>

      <!-- Link with class -->
      <%= link_to 'Edit', edit_post_path(@post), class: 'btn btn-primary' %>

      <!-- Link with delete -->
      <%= link_to 'Delete', post_path(@post), 
          method: :delete, 
          data: { confirm: 'Are you sure?' }, 
          class: 'btn btn-danger' %>

      <!-- Link in block -->
      <%= link_to post_path(@post), class: 'card' do %>
        <h3><%= @post.title %></h3>
        <p><%= @post.content %></p>
      <% end %>

      <!-- Button as link -->
      <%= button_to 'Submit', posts_path, method: :post %>
    ERB
  end

  def self.path_vs_url
    {
      "path_helper" => "/posts/1",
      "url_helper" => "http://example.com/posts/1",
      "use_case_path" => "Within same website (faster)",
      "use_case_url" => "In emails, redirects, external sites"
    }
  end

  def self.active_link_helper
    <<~RUBY
      # app/helpers/application_helper.rb
      def active_class(path)
        current_page?(path) ? 'active' : ''
      end

      # Usage in view:
      # <%= link_to 'Home', root_path, class: active_class(root_path) %>
    RUBY
  end
end

class ViewsExercise3
  def self.simple_partial
    <<~ERB
      <!-- app/views/posts/_post.html.erb -->
      <div class="post-card">
        <h3><%= link_to post.title, post_path(post) %></h3>
        <p><%= post.preview %></p>
        <small>By <%= post.user.name %></small>
      </div>
    ERB
  end

  def self.partial_usage
    <<~ERB
      <!-- app/views/posts/index.html.erb -->
      <h1>Posts</h1>

      <!-- Render single partial -->
      <%= render 'post', post: @post %>

      <!-- Render collection -->
      <%= render @posts %>
      <!-- Same as: <%= render 'post', collection: @posts, as: :post %> -->

      <!-- Render with locals -->
      <%= render 'shared/notice', message: 'Post created!' %>

      <!-- Conditional render -->
      <% if @posts.any? %>
        <%= render @posts %>
      <% else %>
        <p>No posts yet</p>
      <% end %>
    ERB
  end

  def self.nested_partial
    <<~ERB
      <!-- app/views/posts/show.html.erb -->
      <h1><%= @post.title %></h1>
      <p><%= @post.content %></p>

      <div class="comments">
        <h3>Comments</h3>
        <%= render 'comments/list', comments: @post.comments %>
      </div>

      <!-- app/views/comments/_list.html.erb -->
      <% comments.each do |comment| %>
        <%= render 'comment', comment: comment %>
      <% end %>

      <!-- app/views/comments/_comment.html.erb -->
      <div class="comment">
        <strong><%= comment.user.name %></strong>
        <p><%= comment.content %></p>
      </div>
    ERB
  end
end

class ViewsExercise4
  def self.layout_structure
    <<~ERB
      <!-- app/views/layouts/application.html.erb -->
      <!DOCTYPE html>
      <html>
        <head>
          <title>My App</title>
          <%= csrf_meta_tags %>
          <%= csp_meta_tag %>
          <%= stylesheet_link_tag "application" %>
          <%= javascript_importmap_tags %>
        </head>

        <body>
          <%= render 'shared/navbar' %>

          <main class="container">
            <% if notice %>
              <div class="alert alert-success"><%= notice %></div>
            <% end %>

            <% if alert %>
              <div class="alert alert-danger"><%= alert %></div>
            <% end %>

            <%= yield %>
          </main>

          <%= render 'shared/footer' %>
        </body>
      </html>
    ERB
  end

  def self.custom_layout
    <<~RUBY
      # app/controllers/admin/posts_controller.rb
      class Admin::PostsController < ApplicationController
        layout 'admin'
        
        # Uses app/views/layouts/admin.html.erb
      end
    RUBY
  end

  def self.conditional_layout
    <<~RUBY
      # app/controllers/pages_controller.rb
      class PagesController < ApplicationController
        layout :choose_layout

        private

        def choose_layout
          if action_name == 'landing'
            'landing'
          else
            'application'
          end
        end
      end
    RUBY
  end
end

class ViewsExercise5
  def self.template_helpers
    <<~ERB
      <!-- String helpers -->
      <%= truncate(@post.content, length: 100) %>
      <%= pluralize(@posts.count, 'post') %>
      <%= @post.title.upcase %>

      <!-- Number helpers -->
      <%= number_to_currency(@price) %>
      <%= number_to_percentage(0.85) %>
      <%= number_to_human(1234567) %>

      <!-- Date helpers -->
      <%= @post.created_at.strftime('%B %d, %Y') %>
      <%= time_ago_in_words(@post.created_at) %>
      <%= @post.created_at.to_formatted_s(:short) %>

      <!-- Tag helpers -->
      <%= tag.div 'Content', class: 'box' %>
      <%= content_tag :section, 'Hello', id: 'intro' %>
    ERB
  end

  def self.content_tag_examples
    <<~ERB
      <%= content_tag :h1, @post.title %>

      <%= content_tag :div, class: 'post' do %>
        <h2><%= @post.title %></h2>
        <p><%= @post.content %></p>
      <% end %>

      <%= tag.section(
        tag.h2(@post.title) +
        tag.p(@post.content),
        id: 'post', class: 'article'
      ) %>
    ERB
  end
end

class ViewsExercise6
  def self.custom_helper
    <<~RUBY
      # app/helpers/posts_helper.rb
      module PostsHelper
        def post_status_badge(post)
          status = post.published? ? 'published' : 'draft'
          classes = post.published? ? 'badge-success' : 'badge-warning'
          tag.span(status.titleize, class: "badge #{classes}")
        end

        def post_author_link(post)
          link_to post.user.name, user_path(post.user)
        end

        def active_if_current(path)
          current_page?(path) ? 'active' : ''
        end
      end

      # Usage in views:
      # <%= post_status_badge(@post) %>
      # <%= post_author_link(@post) %>
      # <%= link_to 'Home', root_path, class: active_if_current(root_path) %>
    RUBY
  end

  def self.helper_testing
    <<~RUBY
      # spec/helpers/posts_helper_spec.rb
      describe PostsHelper do
        describe '#post_status_badge' do
          it 'returns published badge for published post' do
            post = create(:post, published: true)
            result = post_status_badge(post)
            expect(result).to include('badge-success')
            expect(result).to include('Published')
          end
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_erb
  puts ViewsExercise1.erb_basics
end

def solution_forms
  puts ViewsExercise1.form_helpers
end

def solution_partials
  puts ViewsExercise3.simple_partial
  puts "\n"
  puts ViewsExercise3.partial_usage
end

if __FILE__ == $0
  puts "===== VIEWS EXERCISES ====="
  solution_erb
end
