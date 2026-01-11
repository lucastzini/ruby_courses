# Forms & Validation - Error Handling - Exercises
# Master handling and displaying validation errors in Rails

class ErrorHandlingExercise1
  def self.error_messages
    <<~RUBY
      class Post < ApplicationRecord
        validates :title, presence: true
        validates :body, presence: true, length: { minimum: 10 }
      end

      post = Post.new
      post.valid? # => false

      # Get all errors
      post.errors.messages
      # => { title: ["can't be blank"], body: ["can't be blank", "is too short (minimum is 10 characters)"] }

      # Full messages
      post.errors.full_messages
      # => ["Title can't be blank", "Body can't be blank", "Body is too short..."]

      # Get specific attribute errors
      post.errors[:title]   # => ["can't be blank"]
      post.errors[:body]    # => ["can't be blank", "is too short..."]
    RUBY
  end

  def self.error_checking
    <<~RUBY
      post = Post.new
      post.valid?

      # Check for errors
      if post.errors.any?
        post.errors.each do |attribute, error|
          puts "#{attribute}: #{error}"
        end
      end

      # Check specific field
      if post.errors[:title].any?
        puts post.errors[:title].first
      end

      # Count errors
      post.errors.count
      post.errors.size
    RUBY
  end
end

class ErrorHandlingExercise2
  def self.form_errors_in_views
    <<~ERB
      <!-- app/views/posts/new.html.erb -->

      <%= form_with(model: post) do |f| %>
        <% if post.errors.any? %>
          <div id="error_explanation">
            <h2><%= pluralize(post.errors.count, "error") %> prohibited this post from being saved:</h2>
            <ul>
              <% post.errors.full_messages.each do |message| %>
                <li><%= message %></li>
              <% end %>
            </ul>
          </div>
        <% end %>

        <div class="field">
          <%= f.label :title %>
          <%= f.text_field :title %>
          <% if post.errors[:title].any? %>
            <span class="error"><%= post.errors[:title].join(", ") %></span>
          <% end %>
        </div>

        <div class="field">
          <%= f.label :body %>
          <%= f.text_area :body %>
        </div>

        <div class="actions">
          <%= f.submit "Create Post" %>
        </div>
      <% end %>
    ERB
  end

  def self.error_helper
    <<~RUBY
      # app/helpers/form_helper.rb
      module FormHelper
        def error_messages_for(object)
          return nil if object.errors.empty?

          content_tag(:div, id: "error_explanation", class: "error-box") do
            content_tag(:h2) do
              "#{pluralize(object.errors.count, 'error')} occurred:"
            end + content_tag(:ul) do
              object.errors.full_messages.map { |msg| content_tag(:li, msg) }.join.html_safe
            end
          end
        end

        def field_with_errors(object, attribute)
          if object.errors[attribute].any?
            content_tag(:span, class: "field-error") do
              object.errors[attribute].join(", ")
            end
          end
        end
      end

      # Usage in view:
      <%= error_messages_for @post %>
      <%= field_with_errors @post, :title %>
    RUBY
  end
end

class ErrorHandlingExercise3
  def self.custom_error_messages
    <<~RUBY
      # config/locales/en.yml
      en:
        activerecord:
          models:
            post: Post
            comment: Comment
          attributes:
            post:
              title: Title
              body: Body
          errors:
            models:
              post:
                attributes:
                  title:
                    blank: "Title is required"
                  body:
                    too_short: "Body must be longer than 10 chars"

      # In model:
      class Post < ApplicationRecord
        validates :title, presence: { message: :blank }
        validates :body, length: { minimum: 10, message: :too_short }
      end
    RUBY
  end

  def self.nested_errors
    <<~RUBY
      class Post < ApplicationRecord
        has_many :comments
        validates_associated :comments
      end

      class Comment < ApplicationRecord
        belongs_to :post
        validates :body, presence: true
      end

      # Get nested errors
      post = Post.new(comments: [Comment.new])
      post.valid?
      post.errors.messages
      # => { "comments.body" => ["can't be blank"] }

      post.errors[:comments]
      # => ["Body can't be blank"]
    RUBY
  end
end

class ErrorHandlingExercise4
  def self.controller_error_handling
    <<~RUBY
      class PostsController < ApplicationController
        def create
          @post = Post.new(post_params)

          if @post.save
            redirect_to @post, notice: "Post created successfully"
          else
            # Re-render form with errors
            @errors = @post.errors
            render :new, status: :unprocessable_entity
          end
        end

        def update
          @post = Post.find(params[:id])

          if @post.update(post_params)
            redirect_to @post, notice: "Post updated"
          else
            render :edit, status: :unprocessable_entity
          end
        end

        private

        def post_params
          params.require(:post).permit(:title, :body)
        end
      end
    RUBY
  end

  def self.api_error_responses
    <<~RUBY
      class Api::PostsController < ApplicationController
        def create
          @post = Post.new(post_params)

          if @post.save
            render json: @post, status: :created
          else
            render json: {
              errors: @post.errors.messages,
              message: "Post could not be created"
            }, status: :unprocessable_entity
          end
        end

        # Error response format:
        # {
        #   "errors": {
        #     "title": ["can't be blank"],
        #     "body": ["is too short"]
        #   },
        #   "message": "Post could not be created"
        # }
      end
    RUBY
  end
end

# Solution Functions
def solution_error_messages
  puts ErrorHandlingExercise1.error_messages
end

def solution_form_errors
  puts ErrorHandlingExercise2.form_errors_in_views
end

if __FILE__ == $0
  puts "===== ERROR HANDLING EXERCISES ====="
  solution_error_messages
end
