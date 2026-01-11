# Front-end Integration - JavaScript Integration - Exercises
# Master AJAX and Rails UJS for dynamic interactions

class JavascriptIntegrationExercise1
  def self.rails_ujs_basics
    <<~RUBY
      <!-- Rails UJS (Unobtrusive JavaScript) -->
      <!-- app/views/layouts/application.html.erb -->
      <!DOCTYPE html>
      <html>
        <head>
          <%= javascript_pack_tag 'application' %>
        </head>
        <body>
          <div id="app">
            <%= yield %>
          </div>
        </body>
      </html>

      <!-- Using UJS attributes in views -->
      <%= link_to 'Delete', post_path(post), method: :delete, 
          data: { confirm: 'Are you sure?' }, class: 'btn btn-danger' %>
      <!-- Generates: <a href="/posts/1" data-method="delete" 
           data-confirm="Are you sure?" class="btn btn-danger">Delete</a> -->

      <!-- AJAX link -->
      <%= link_to 'Like', post_likes_path(post), method: :post, 
          remote: true, class: 'btn btn-outline-heart' %>
      <!-- Sends POST request via AJAX -->

      <!-- Remote form -->
      <%= form_with model: @comment, local: false do |f| %>
        <%= f.text_area :body %>
        <%= f.submit 'Post Comment' %>
      <% end %>
      <!-- form_with local: false sends AJAX -->

      <!-- Disable button after submit -->
      <%= f.submit 'Save', 
          data: { disable_with: 'Saving...' } %>
    RUBY
  end

  def self.ajax_with_js_erb
    <<~RUBY
      <!-- app/views/comments/create.js.erb -->
      <!-- This file runs as JavaScript when AJAX completes -->

      // Append new comment to page
      document.getElementById('comments').insertAdjacentHTML('beforeend', 
        '<%= escape_javascript(render(@comment)) %>');

      // Clear form
      document.getElementById('comment_body').value = '';

      // Show success message
      document.getElementById('flash').innerHTML = 
        '<div class="alert alert-success">Comment posted!</div>';

      // Update counter
      document.getElementById('comment-count').textContent = 
        '<%= @post.comments.count %>';

      // Trigger animation
      document.querySelector('.comment:last-child').classList.add('fade-in');

      // app/views/posts/update.js.erb
      // Update post title without reload
      document.getElementById('post-title').textContent = '<%= @post.title %>';
      document.getElementById('post-body').innerHTML = 
        '<%= escape_javascript(@post.body) %>';
    RUBY
  end
end

class JavascriptIntegrationExercise2
  def self.rails_event_handlers
    <<~RUBY
      <!-- Rails data attributes with JavaScript -->
      <!-- app/views/posts/index.html.erb -->

      <%= link_to 'Add to favorites', 
          post_favorites_path(post), 
          method: :post, 
          remote: true,
          data: { 
            action: 'click->favorite#toggle',
            post_id: post.id 
          },
          class: 'btn btn-star' %>

      <!-- Handling turbolinks / Turbo -->
      <!-- app/javascript/packs/application.js -->
      import Rails from '@rails/ujs'
      import * as ActiveStorage from '@rails/activestorage'

      Rails.start()
      ActiveStorage.start()

      // Custom event handlers
      document.addEventListener('ajax:success', (event) => {
        const detail = event.detail;
        const xhr = detail[2];
        const status = detail[2].status;
        
        if (status === 200) {
          console.log('AJAX request successful');
          document.getElementById('status').textContent = 'Saved!';
        }
      });

      document.addEventListener('ajax:error', (event) => {
        console.error('AJAX request failed');
        document.getElementById('error').textContent = 'Error saving';
      });

      // Before sending
      document.addEventListener('ajax:beforeSend', (event) => {
        document.getElementById('loading').style.display = 'block';
      });

      // After completion
      document.addEventListener('ajax:complete', (event) => {
        document.getElementById('loading').style.display = 'none';
      });
    RUBY
  end

  def self.form_validation
    <<~RUBY
      <!-- Client-side form validation -->
      <%= form_with model: @post, local: true do |f| %>
        <div class="mb-3">
          <%= f.label :title %>
          <%= f.text_field :title, 
              class: 'form-control',
              required: true,
              minlength: 5,
              maxlength: 100,
              pattern: '[a-zA-Z0-9 ]*',
              data: { validate: 'true' } %>
          <small class="form-text text-danger" id="title-error"></small>
        </div>

        <div class="mb-3">
          <%= f.label :email %>
          <%= f.email_field :email,
              class: 'form-control',
              required: true,
              data: { validate: 'email' } %>
        </div>

        <div class="mb-3">
          <%= f.label :body %>
          <%= f.text_area :body,
              class: 'form-control',
              required: true,
              minlength: 10 %>
          <small class="form-text text-muted">
            Min 10 characters
          </small>
        </div>

        <%= f.submit 'Save', class: 'btn btn-primary' %>
      <% end %>

      <!-- JavaScript validation -->
      <!-- app/javascript/form-validator.js -->
      export function validateForm(form) {
        const inputs = form.querySelectorAll('[data-validate]');
        let isValid = true;

        inputs.forEach(input => {
          if (!validateField(input)) {
            isValid = false;
          }
        });

        return isValid;
      }

      function validateField(field) {
        const type = field.getAttribute('data-validate');
        
        if (type === 'email') {
          const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
          if (!emailRegex.test(field.value)) {
            showError(field, 'Invalid email');
            return false;
          }
        }
        return true;
      }

      function showError(field, message) {
        field.classList.add('is-invalid');
        const errorEl = document.getElementById(field.id + '-error');
        if (errorEl) errorEl.textContent = message;
      }
    RUBY
  end
end

# Solution Functions
def solution_rails_ujs
  puts JavascriptIntegrationExercise1.rails_ujs_basics
end

def solution_ajax
  puts JavascriptIntegrationExercise1.ajax_with_js_erb
end

if __FILE__ == $0
  puts "===== JAVASCRIPT INTEGRATION EXERCISES ====="
  solution_rails_ujs
end
