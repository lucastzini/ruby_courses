# Authentication - Devise Setup - Exercises
# Master the Devise gem for user authentication

class DeviseExercise1
  def self.devise_installation
    <<~BASH
      # Gemfile
      gem 'devise'

      # Install
      bundle install
      rails generate devise:install

      # Generate User model with Devise
      rails generate devise User
      rails db:migrate
    BASH
  end

  def self.devise_user_model
    <<~RUBY
      # app/models/user.rb
      class User < ApplicationRecord
        devise :database_authenticatable, :registerable,
               :recoverable, :rememberable, :validatable

        # Available modules:
        # :database_authenticatable - hash passwords & authenticate
        # :registerable - sign up process
        # :recoverable - password reset
        # :rememberable - remember me
        # :validatable - email/password validation
        # :lockable - lock account after failed attempts
        # :timeoutable - timeout session
        # :trackable - track login attempts
        # :confirmable - email confirmation
        # :omniauthable - OAuth integration

        has_many :posts, dependent: :destroy

        validates :username, uniqueness: true, presence: true
      end

      # Migration includes:
      # - email
      # - encrypted_password
      # - remember_created_at
      # - failed_attempts
      # - locked_at
      # - last_sign_in_at
      # - current_sign_in_at
    RUBY
  end

  def self.devise_controller_integration
    <<~RUBY
      # app/controllers/application_controller.rb
      class ApplicationController < ActionController::Base
        before_action :authenticate_user!
        helper_method :current_user, :user_signed_in?

        def authenticate_user!
          redirect_to new_user_session_path unless user_signed_in?
        end

        def current_user
          @current_user ||= User.find(session[:user_id]) if session[:user_id]
        end

        def user_signed_in?
          current_user.present?
        end
      end

      # Skip authentication for public pages
      class PagesController < ApplicationController
        skip_before_action :authenticate_user!, only: [:home, :about]
      end

      # Devise provides helpers automatically:
      # - current_user
      # - user_signed_in?
      # - authenticate_user!
      # - user_session
      # - user_path
      # - new_user_session_path (login)
      # - new_user_registration_path (signup)
      # - destroy_user_session_path (logout)
    RUBY
  end
end

class DeviseExercise2
  def self.devise_routes
    <<~RUBY
      # config/routes.rb
      Rails.application.routes.draw do
        devise_for :users

        # This generates:
        # POST   /users/sign_in (new_user_session_path)
        # DELETE /users/sign_out
        # POST   /users/sign_up (new_user_registration_path)
        # GET    /users/edit
        # PATCH  /users (registrations_path)
        # POST   /users/password/new (new_user_password_path)
        # PATCH  /users/password
        # POST   /users/confirmation/new
        # GET    /users/confirmation

        # Custom configuration
        devise_for :users, controllers: {
          registrations: 'users/registrations',
          sessions: 'users/sessions',
          passwords: 'users/passwords'
        }

        # Customize path
        devise_for :users, path: 'accounts', path_names: {
          sign_in: 'login',
          sign_out: 'logout',
          sign_up: 'register'
        }
      end
    RUBY
  end

  def self.devise_views_customization
    <<~ERB
      <!-- app/views/devise/registrations/new.html.erb -->
      <div class="auth-container">
        <h2>Sign Up</h2>

        <%= form_with model: resource, as: resource_name do |f| %>
          <% if resource.errors.any? %>
            <div id="error_explanation">
              <h2><%= pluralize(resource.errors.count, "error") %></h2>
              <ul>
                <% resource.errors.full_messages.each do |message| %>
                  <li><%= message %></li>
                <% end %>
              </ul>
            </div>
          <% end %>

          <div class="field">
            <%= f.label :email %>
            <%= f.email_field :email, autofocus: true %>
          </div>

          <div class="field">
            <%= f.label :password %>
            <%= f.password_field :password, autocomplete: "new-password" %>
          </div>

          <div class="field">
            <%= f.label :password_confirmation %>
            <%= f.password_field :password_confirmation, autocomplete: "new-password" %>
          </div>

          <div class="actions">
            <%= f.submit "Sign up" %>
          </div>
        <% end %>

        <%= render "devise/shared/links" %>
      </div>
    ERB
  end
end

class DeviseExercise3
  def self.devise_confirmable
    <<~RUBY
      # app/models/user.rb
      class User < ApplicationRecord
        devise :database_authenticatable, :registerable,
               :recoverable, :rememberable, :validatable,
               :confirmable

        # Migration adds:
        # - confirmation_token
        # - confirmed_at
        # - confirmation_sent_at
        # - unconfirmed_email
      end

      # config/initializers/devise.rb
      Devise.setup do |config|
        config.mailer_sender = 'noreply@example.com'

        config.confirm_within = 3.days
        config.allow_unconfirmed_access_for = 2.days
      end

      # Mailer
      class UserMailer < ApplicationMailer
        default from: 'noreply@example.com'

        def confirmation_instructions(user, token, opts={})
          @user = user
          @token = token
          mail(to: user.email, subject: 'Confirm your account')
        end

        def reset_password_instructions(user, token, opts={})
          @user = user
          @token = token
          mail(to: user.email, subject: 'Reset password')
        end
      end
    RUBY
  end

  def self.devise_custom_controller
    <<~RUBY
      # app/controllers/users/sessions_controller.rb
      module Users
        class SessionsController < Devise::SessionsController
          def create
            super do |resource|
              # Custom logic after sign in
              resource.update(last_sign_in_at: Time.current)
              sign_in resource
            end
          end

          def destroy
            # Custom logic before sign out
            current_user.update(last_sign_in_at: Time.current)
            super
          end
        end
      end

      # config/routes.rb
      devise_for :users, controllers: {
        sessions: 'users/sessions'
      }
    RUBY
  end
end

class DeviseExercise4
  def self.devise_security_features
    <<~RUBY
      # app/models/user.rb
      class User < ApplicationRecord
        devise :database_authenticatable, :registerable,
               :recoverable, :rememberable, :validatable,
               :lockable, :trackable, :timeoutable

        # Lockable options:
        # failed_attempts: 5
        # unlock_strategy: :time or :email
        # unlock_in: 1.hour

        # Trackable tracks:
        # - sign_in_count
        # - current_sign_in_at
        # - last_sign_in_at
        # - current_sign_in_ip
        # - last_sign_in_ip

        # Timeoutable:
        # timeout_in: 30.minutes
      end

      # config/initializers/devise.rb
      Devise.setup do |config|
        config.timeout_in = 30.minutes
        config.lock_strategy = :failed_attempts
        config.unlock_strategy = :time
        config.maximum_attempts = 5
        config.unlock_in = 1.hour

        config.stretches = 12  # Password stretches for security
        config.secure_password_length = 8..128
      end
    RUBY
  end
end

# Solution Functions
def solution_devise_setup
  puts DeviseExercise1.devise_installation
end

def solution_devise_routes
  puts DeviseExercise2.devise_routes
end

if __FILE__ == $0
  puts "===== DEVISE EXERCISES ====="
  solution_devise_setup
end
