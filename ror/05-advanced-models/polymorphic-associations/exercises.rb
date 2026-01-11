# Advanced Models - Polymorphic Associations - Exercises
# Associate models to multiple different types

class PolymorphicExercise1
  def self.polymorphic_basics
    <<~RUBY
      # Database setup
      class CreateComments < ActiveRecord::Migration[6.0]
        def change
          create_table :comments do |t|
            t.text :body
            t.references :user, foreign_key: true
            t.references :commentable, polymorphic: true
            # Adds: commentable_type and commentable_id columns
            t.timestamps
          end
        end
      end

      # Models
      class User < ApplicationRecord
        has_many :comments, dependent: :destroy
      end

      class Comment < ApplicationRecord
        belongs_to :user
        belongs_to :commentable, polymorphic: true

        validates :body, presence: true
      end

      class Post < ApplicationRecord
        has_many :comments, as: :commentable, dependent: :destroy
      end

      class Article < ApplicationRecord
        has_many :comments, as: :commentable, dependent: :destroy
      end

      class Photo < ApplicationRecord
        has_many :comments, as: :commentable, dependent: :destroy
      end

      # Usage
      post = Post.first
      post.comments.create(body: "Great post!", user_id: 1)

      article = Article.first
      article.comments.create(body: "Interesting article", user_id: 2)

      # Comments table has both:
      # commentable_type = "Post"  or  "Article"
      # commentable_id = 1

      comment = Comment.first
      comment.commentable  # Returns the Post or Article
      comment.commentable_type  # "Post"
      comment.commentable_id    # 1
    RUBY
  end

  def self.polymorphic_naming_conventions
    <<~RUBY
      # Convention: plural association name matches singular type
      # belongs_to :commentable
      # has_many :comments, as: :commentable
      #
      # commentable_type stores "Post", "Article", etc
      # commentable_id stores the id

      # You can use custom names:
      class Reaction < ApplicationRecord
        belongs_to :reactable, polymorphic: true
      end

      class Post < ApplicationRecord
        has_many :reactions, as: :reactable
      end

      # But stick to conventions for clarity!
    RUBY
  end
end

class PolymorphicExercise2
  def self.polymorphic_scopes_and_queries
    <<~RUBY
      # Filter by type
      Comment.where(commentable_type: 'Post')
      Comment.where(commentable_type: 'Article')

      # Or using model names
      post_comments = Comment.where(commentable_type: Post.base_class.name)

      # Get comments for specific record
      post = Post.first
      post.comments  # Uses as: :commentable

      # Get all commentable items
      post = Post.first
      post.comments.map(&:commentable)  # All different types

      # Eager loading with polymorphic
      comments = Comment.includes(:commentable)
      comments.each do |comment|
        puts comment.commentable.class.name
      end

      # Scopes
      class Comment < ApplicationRecord
        scope :for_posts, -> { where(commentable_type: 'Post') }
        scope :for_articles, -> { where(commentable_type: 'Article') }
      end
    RUBY
  end

  def self.polymorphic_with_stl
    <<~RUBY
      # Combining polymorphic with STI
      class Attachment < ApplicationRecord
        belongs_to :attachable, polymorphic: true
      end

      class ImageAttachment < Attachment
        validates :image_type, inclusion: { in: %w(png jpg gif) }
      end

      class DocumentAttachment < Attachment
        validates :document_type, inclusion: { in: %w(pdf doc) }
      end

      class Post < ApplicationRecord
        has_many :attachments, as: :attachable
        has_many :image_attachments, -> { where(type: 'ImageAttachment') },
                 as: :attachable, class_name: 'ImageAttachment'
        has_many :document_attachments, -> { where(type: 'DocumentAttachment') },
                 as: :attachable, class_name: 'DocumentAttachment'
      end

      # Usage
      post = Post.first
      post.attachments  # All attachments
      post.image_attachments  # Only images
      post.document_attachments  # Only documents
    RUBY
  end
end

class PolymorphicExercise3
  def self.polymorphic_form
    <<~ERB
      <!-- Creating a comment on a post -->
      <% if @commentable.is_a?(Post) %>
        <h3>Comment on <%= @commentable.title %></h3>
      <% elsif @commentable.is_a?(Article) %>
        <h3>Comment on <%= @commentable.headline %></h3>
      <% end %>

      <%= form_with model: [@commentable, @comment] do |f| %>
        <div class="field">
          <%= f.label :body %>
          <%= f.text_area :body %>
        </div>

        <div class="actions">
          <%= f.submit "Add comment" %>
        </div>
      <% end %>

      <!-- Routing with polymorphic -->
      post_comment_path(@post, @comment)
      article_comment_path(@article, @comment)

      <!-- Or use polymorphic_path helper -->
      <%= polymorphic_path(@commentable) %>
      <%= polymorphic_path([@commentable, @comment]) %>
    ERB
  end

  def self.polymorphic_controller
    <<~RUBY
      # routes.rb
      resources :posts do
        resources :comments
      end
      resources :articles do
        resources :comments
      end

      # Single comments controller handles both
      class CommentsController < ApplicationController
        before_action :set_commentable

        def create
          @comment = @commentable.comments.build(comment_params)
          if @comment.save
            redirect_to @commentable, notice: "Comment added"
          else
            render :new
          end
        end

        private

        def set_commentable
          if params[:post_id]
            @commentable = Post.find(params[:post_id])
          elsif params[:article_id]
            @commentable = Article.find(params[:article_id])
          end
        end

        def comment_params
          params.require(:comment).permit(:body)
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_polymorphic_basics
  puts PolymorphicExercise1.polymorphic_basics
end

def solution_polymorphic_queries
  puts PolymorphicExercise2.polymorphic_scopes_and_queries
end

if __FILE__ == $0
  puts "===== POLYMORPHIC EXERCISES ====="
  solution_polymorphic_basics
end
