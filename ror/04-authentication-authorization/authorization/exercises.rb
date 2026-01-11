# Authentication - Authorization - Exercises
# Master controlling what authenticated users can access

class AuthorizationExercise1
  def self.simple_authorization
    <<~RUBY
      class PostsController < ApplicationController
        before_action :authenticate_user!
        before_action :authorize_user!, only: [:edit, :update, :destroy]

        def edit
          @post = Post.find(params[:id])
        end

        private

        def authorize_user!
          @post = Post.find(params[:id])
          unless @post.user == current_user
            flash[:alert] = "Not authorized"
            redirect_to posts_path
          end
        end
      end

      # In view:
      <% if @post.user == current_user %>
        <%= link_to "Edit", edit_post_path(@post) %>
        <%= link_to "Delete", post_path(@post), method: :delete %>
      <% end %>
    RUBY
  end

  def self.role_based_authorization
    <<~RUBY
      # Database migration
      class CreateUsers < ActiveRecord::Migration[6.0]
        def change
          create_table :users do |t|
            t.string :email
            t.integer :role, default: 0  # enum
            t.timestamps
          end
        end
      end

      class User < ApplicationRecord
        enum role: { user: 0, moderator: 1, admin: 2 }

        def admin?
          role == :admin
        end

        def moderator?
          role >= :moderator
        end
      end

      class ApplicationController < ActionController::Base
        def authorize_admin!
          unless current_user&.admin?
            flash[:alert] = "Admin only"
            redirect_to root_path
          end
        end

        def authorize_moderator!
          unless current_user&.moderator?
            flash[:alert] = "Not authorized"
            redirect_to root_path
          end
        end
      end

      class PostsController < ApplicationController
        before_action :authorize_moderator!, only: [:approve]

        def approve
          @post = Post.find(params[:id])
          @post.update(approved: true)
          redirect_to @post
        end
      end
    RUBY
  end
end

class AuthorizationExercise2
  def self.pundit_setup
    <<~RUBY
      # Gemfile
      gem 'pundit'

      # Bundle and setup
      bundle install
      rails generate pundit:install

      # app/policies/application_policy.rb
      class ApplicationPolicy
        attr_reader :user, :record

        def initialize(user, record)
          @user = user
          @record = record
        end

        def index?
          false
        end

        def show?
          false
        end

        def create?
          user.present?
        end

        def new?
          create?
        end

        def update?
          user.present? && record.user == user
        end

        def edit?
          update?
        end

        def destroy?
          update?
        end
      end
    RUBY
  end

  def self.pundit_policies
    <<~RUBY
      # app/policies/post_policy.rb
      class PostPolicy < ApplicationPolicy
        def create?
          user.present?
        end

        def update?
          user == record.user || user.admin?
        end

        def destroy?
          user == record.user || user.admin?
        end

        def publish?
          user.admin? || user.moderator?
        end

        class Scope
          attr_reader :user, :scope

          def initialize(user, scope)
            @user = user
            @scope = scope
          end

          def resolve
            if user.admin?
              scope.all
            else
              scope.where(published: true)
            end
          end
        end
      end

      # Controller usage
      class PostsController < ApplicationController
        def index
          @posts = policy_scope(Post)
        end

        def create
          @post = Post.new(post_params)
          authorize @post

          if @post.save
            redirect_to @post
          else
            render :new
          end
        end

        def update
          @post = Post.find(params[:id])
          authorize @post

          if @post.update(post_params)
            redirect_to @post
          else
            render :edit
          end
        end
      end

      # View usage
      <% if policy(@post).update? %>
        <%= link_to "Edit", edit_post_path(@post) %>
      <% end %>

      <% if policy(@post).destroy? %>
        <%= link_to "Delete", post_path(@post), method: :delete %>
      <% end %>
    RUBY
  end
end

class AuthorizationExercise3
  def self.cancan_setup
    <<~RUBY
      # Gemfile
      gem 'cancan'

      # app/models/ability.rb
      class Ability
        include CanCan::Ability

        def initialize(user)
          user ||= User.new  # Anonymous user

          if user.admin?
            can :manage, :all
          elsif user.moderator?
            can :read, Post
            can :manage, Post, user_id: user.id
            can :manage, Comment, user_id: user.id
            can :approve, Post
          else
            can :read, [Post, Comment]
            can :manage, Post, user_id: user.id
            can :manage, Comment, user_id: user.id
          end
        end
      end

      # Controller usage
      class PostsController < ApplicationController
        load_and_authorize_resource

        def index
          # @posts automatically loaded and authorized
        end

        def create
          @post = Post.new(post_params)
          authorize_resource!
          @post.save
        end
      end

      # View
      <% if can? :edit, @post %>
        <%= link_to "Edit", edit_post_path(@post) %>
      <% end %>
    RUBY
  end
end

class AuthorizationExercise4
  def self.attribute_level_authorization
    <<~RUBY
      class PostPolicy < ApplicationPolicy
        def permitted_attributes
          if user.admin?
            [:title, :body, :published, :featured, :admin_notes]
          elsif user.moderator?
            [:title, :body, :published]
          else
            [:title, :body]
          end
        end
      end

      class PostsController < ApplicationController
        def update
          @post = Post.find(params[:id])
          authorize @post

          permitted = policy(@post).permitted_attributes
          @post.update(post_params.slice(*permitted))
          redirect_to @post
        end

        private

        def post_params
          params.require(:post).permit!
        end
      end

      # Alternative: Separate policy scopes
      class Post < ApplicationRecord
        def self.public_attributes
          [:title, :body, :published]
        end

        def self.admin_attributes
          [:title, :body, :published, :featured, :admin_notes, :admin_ip]
        end
      end
    RUBY
  end

  def self.time_based_authorization
    <<~RUBY
      class PostPolicy < ApplicationPolicy
        def update?
          return false unless user == record.user
          # Can only edit within 1 hour of creation
          record.created_at > 1.hour.ago
        end

        def delete_own?
          user == record.user && record.published_at.nil?
        end
      end

      class CommentPolicy < ApplicationPolicy
        def delete?
          user == record.user && record.created_at > 5.minutes.ago
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_simple_auth
  puts AuthorizationExercise1.simple_authorization
end

def solution_pundit
  puts AuthorizationExercise2.pundit_setup
end

if __FILE__ == $0
  puts "===== AUTHORIZATION EXERCISES ====="
  solution_simple_auth
end
