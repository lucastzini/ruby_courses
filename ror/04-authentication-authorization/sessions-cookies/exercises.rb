# Authentication - Sessions & Cookies - Exercises
# Master session management and cookie handling in Rails

class SessionsExercise1
  def self.session_basics
    <<~RUBY
      # Sessions are stored on the server, data is secure
      class SessionsController < ApplicationController
        def create
          user = User.find_by(email: params[:email])
          if user&.authenticate(params[:password])
            session[:user_id] = user.id
            session[:logged_in_at] = Time.current
            redirect_to root_path, notice: "Logged in successfully"
          else
            render :new
          end
        end

        def destroy
          session[:user_id] = nil
          session.delete(:user_id)  # Also works
          redirect_to root_path, notice: "Logged out"
        end
      end

      # Access session data
      current_user_id = session[:user_id]
    RUBY
  end

  def self.session_storage_options
    <<~RUBY
      # config/initializers/session_store.rb

      # 1. Cookie-based store (default, most common)
      Rails.application.config.session_store :cookie_store, key: '_app_session'

      # 2. Cache store (uses Rails.cache, expires with cache)
      Rails.application.config.session_store :cache_store

      # 3. Active Record store (stores in database)
      require 'action_dispatch/middleware/session/active_record_store'
      Rails.application.config.session_store :active_record_store

      # Session options
      Rails.application.config.session_options = {
        key: '_session_id',
        secure: true,              # Only sent over HTTPS
        httponly: true,            # Not accessible from JavaScript
        expire_after: 2.weeks,     # Expiration time
        same_site: :lax            # CSRF protection
      }
    RUBY
  end
end

class SessionsExercise2
  def self.cookie_handling
    <<~RUBY
      class PreferencesController < ApplicationController
        def update
          # Set cookie that lasts 1 year
          cookies[:theme] = {
            value: params[:theme],
            expires: 1.year.from_now,
            secure: true,
            httponly: false  # Can be accessed by JavaScript
          }

          # Set permanent cookie
          cookies.permanent[:theme] = params[:theme]

          # Set signed cookie (can't be tampered)
          cookies.encrypted[:remember_me] = {
            value: current_user.id,
            expires: 1.month.from_now
          }

          redirect_to root_path
        end
      end

      # Read cookies
      theme = cookies[:theme]
      user_id = cookies.encrypted[:remember_me]

      # Delete cookie
      cookies.delete(:theme)
    RUBY
  end

  def self.remember_me_functionality
    <<~RUBY
      class SessionsController < ApplicationController
        def create
          user = User.find_by(email: params[:email])
          if user&.authenticate(params[:password])
            session[:user_id] = user.id

            if params[:remember_me]
              # Create persistent token
              user.update(remember_digest: SecureRandom.urlsafe_base64)
              cookies.encrypted[:remember_token] = {
                value: user.remember_digest,
                expires: 1.month.from_now
              }
            end

            redirect_to root_path, notice: "Welcome back!"
          else
            render :new
          end
        end

        def destroy
          session.delete(:user_id)
          cookies.delete(:remember_token)
          redirect_to root_path
        end
      end

      class User < ApplicationRecord
        attr_accessor :remember_token

        def self.digest(string)
          BCrypt::Password.create(string)
        end

        def self.new_token
          SecureRandom.urlsafe_base64
        end

        def remember
          self.remember_token = User.new_token
          update(remember_digest: User.digest(remember_token))
        end

        def authenticated?(attribute, token)
          digest = send("#{attribute}_digest")
          return false if digest.nil?
          BCrypt::Password.new(digest).is_password?(token)
        end
      end
    RUBY
  end
end

class SessionsExercise3
  def self.current_user_helper
    <<~RUBY
      class ApplicationController < ActionController::Base
        helper_method :current_user, :logged_in?

        def current_user
          @current_user ||= User.find_by(id: session[:user_id])
        end

        def logged_in?
          current_user.present?
        end

        def require_login
          unless logged_in?
            redirect_to login_path, alert: "You must log in"
          end
        end

        def require_logout
          if logged_in?
            redirect_to root_path, notice: "Already logged in"
          end
        end
      end

      # In controller:
      class PostsController < ApplicationController
        before_action :require_login, except: [:index, :show]

        def create
          @post = current_user.posts.build(post_params)
          if @post.save
            redirect_to @post
          else
            render :new
          end
        end
      end

      # In view:
      <% if logged_in? %>
        <%= link_to "Profile", current_user %>
        <%= link_to "Logout", logout_path, method: :delete %>
      <% else %>
        <%= link_to "Login", login_path %>
      <% end %>
    RUBY
  end

  def self.session_security
    <<~RUBY
      # config/initializers/secure_session.rb
      Rails.application.config.session_options = {
        key: '_app_session',
        secure: Rails.env.production?,  # HTTPS only in production
        httponly: true,                 # Prevent JavaScript access
        same_site: :lax,                # CSRF protection
        expire_after: 2.weeks
      }

      # CSRF protection is automatic with form_with
      # Tokens are generated and validated

      # Prevent session fixation
      class SessionsController < ApplicationController
        def create
          user = User.authenticate(params[:email], params[:password])
          if user
            reset_session  # Generate new session ID
            session[:user_id] = user.id
            redirect_to root_path
          end
        end

        def destroy
          reset_session
          redirect_to root_path
        end
      end
    RUBY
  end
end

class SessionsExercise4
  def self.multi_factor_auth
    <<~RUBY
      class SessionsController < ApplicationController
        def create
          user = User.find_by(email: params[:email])
          if user&.authenticate(params[:password])
            if user.mfa_enabled?
              # Generate MFA code
              code = SecureRandom.random_bytes(3).unpack1('H*')
              session[:pending_mfa_user_id] = user.id
              session[:mfa_code] = BCrypt::Password.create(code)
              session[:mfa_expires_at] = 5.minutes.from_now

              # Send via email/SMS
              user.send_mfa_code(code)
              render :verify_mfa
            else
              session[:user_id] = user.id
              redirect_to root_path
            end
          else
            render :new
          end
        end

        def verify_mfa
          if session[:mfa_expires_at] < Time.current
            render :mfa_expired
            return
          end

          if verify_code(params[:code])
            session[:user_id] = session[:pending_mfa_user_id]
            session.delete(:pending_mfa_user_id)
            session.delete(:mfa_code)
            redirect_to root_path
          else
            render :verify_mfa, alert: "Invalid code"
          end
        end

        private

        def verify_code(code)
          BCrypt::Password.new(session[:mfa_code]).is_password?(code)
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_sessions
  puts SessionsExercise1.session_basics
end

def solution_cookies
  puts SessionsExercise2.cookie_handling
end

if __FILE__ == $0
  puts "===== SESSIONS & COOKIES EXERCISES ====="
  solution_sessions
end
