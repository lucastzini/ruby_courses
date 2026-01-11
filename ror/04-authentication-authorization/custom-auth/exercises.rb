# Authentication - Custom Authentication - Exercises
# Implement authentication from scratch without gems

class CustomAuthExercise1
  def self.password_hashing
    <<~RUBY
      require 'bcrypt'

      class User < ApplicationRecord
        # Don't store passwords directly!
        # Store hashed password in password_digest column

        def password=(password)
          @password = password
          self.password_digest = BCrypt::Password.create(password)
        end

        def authenticate(password)
          BCrypt::Password.new(password_digest).is_password?(password) ? self : false
        end

        def self.create_with_password(email, password)
          user = new(email: email)
          user.password = password
          user
        end
      end

      # Usage:
      user = User.new(email: "john@example.com")
      user.password = "secure_password"
      user.save

      # Authentication:
      user = User.find_by(email: "john@example.com")
      if user.authenticate("secure_password")
        puts "Password correct!"
      else
        puts "Password incorrect"
      end
    RUBY
  end

  def self.password_validations
    <<~RUBY
      class User < ApplicationRecord
        validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

        validates :password, presence: true, length: { minimum: 8 },
          format: { with: /(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*\W)/,
                    message: "must include uppercase, lowercase, numbers, and symbols" },
          on: :create

        validates :password_confirmation, presence: true, on: :create

        validate :password_confirmation_matches, on: :create

        private

        def password_confirmation_matches
          if password != password_confirmation
            errors.add(:password_confirmation, "doesn't match password")
          end
        end
      end

      # Database migration:
      class CreateUsers < ActiveRecord::Migration[6.0]
        def change
          create_table :users do |t|
            t.string :email, null: false
            t.string :password_digest, null: false
            t.timestamps
          end
          add_index :users, :email, unique: true
        end
      end
    RUBY
  end
end

class CustomAuthExercise2
  def self.password_reset_tokens
    <<~RUBY
      class User < ApplicationRecord
        has_secure_password
        has_many :password_reset_tokens, dependent: :delete_all

        def generate_password_reset_token
          token = SecureRandom.urlsafe_base64
          digest = BCrypt::Password.create(token)
          password_reset_tokens.create(
            digest: digest,
            expires_at: 1.hour.from_now
          )
          token
        end

        def reset_password_with_token(token, new_password)
          reset_token = password_reset_tokens.find_by(...)
          return false unless reset_token&.valid?
          return false if reset_token.expires_at < Time.current

          if update(password: new_password)
            reset_token.destroy
            return true
          end
          false
        end
      end

      class PasswordResetToken < ApplicationRecord
        belongs_to :user

        def valid?
          BCrypt::Password.new(digest).is_password?(token)
        end
      end

      # Controller flow:
      class PasswordResetsController < ApplicationController
        def create
          user = User.find_by(email: params[:email])
          if user
            token = user.generate_password_reset_token
            UserMailer.password_reset(user, token).deliver_later
          end
          redirect_to root_path, notice: "Check your email"
        end

        def update
          token = params[:token]
          user = User.find(params[:user_id])
          if user.reset_password_with_token(token, params[:password])
            redirect_to login_path, notice: "Password reset successful"
          else
            render :edit, alert: "Invalid or expired token"
          end
        end
      end
    RUBY
  end
end

class CustomAuthExercise3
  def self.authentication_controller
    <<~RUBY
      class SessionsController < ApplicationController
        skip_before_action :verify_authenticity_token, only: :api_login

        def new
          render :new
        end

        def create
          email = params[:session][:email]
          password = params[:session][:password]
          user = User.find_by(email: email)

          if user&.authenticate(password)
            reset_session
            session[:user_id] = user.id
            redirect_to root_path, notice: "Logged in!"
          else
            flash.now[:alert] = "Invalid email or password"
            render :new, status: :unprocessable_entity
          end
        end

        def destroy
          session.delete(:user_id)
          redirect_to root_path, notice: "Logged out"
        end

        # API authentication with token
        def api_login
          user = User.find_by(email: params[:email])
          if user&.authenticate(params[:password])
            token = user.generate_auth_token
            render json: { token: token, user: user }
          else
            render json: { error: "Invalid credentials" }, status: :unauthorized
          end
        end
      end
    RUBY
  end

  def self.authentication_filters
    <<~RUBY
      class ApplicationController < ActionController::Base
        before_action :set_current_user
        helper_method :current_user, :logged_in?

        def set_current_user
          @current_user = User.find_by(id: session[:user_id])
        end

        def current_user
          @current_user
        end

        def logged_in?
          current_user.present?
        end

        def require_login
          unless logged_in?
            flash[:alert] = "You must log in"
            redirect_to login_path
          end
        end

        def require_logout
          if logged_in?
            flash[:notice] = "Already logged in"
            redirect_to root_path
          end
        end

        protected :set_current_user
      end

      class PostsController < ApplicationController
        before_action :require_login, except: [:index, :show]
        before_action :set_post, only: [:edit, :update, :destroy]
        before_action :authorize_user!, only: [:edit, :update, :destroy]

        private

        def set_post
          @post = Post.find(params[:id])
        end

        def authorize_user!
          unless current_user == @post.user
            redirect_to @post, alert: "Not authorized"
          end
        end
      end
    RUBY
  end
end

class CustomAuthExercise4
  def self.api_token_auth
    <<~RUBY
      class User < ApplicationRecord
        has_secure_password
        has_many :api_tokens, dependent: :delete_all

        def generate_api_token
          token = SecureRandom.urlsafe_base64(32)
          api_tokens.create!(
            token: token,
            last_used_at: Time.current
          )
          token
        end

        def self.authenticate_with_token(token)
          api_token = ApiToken.find_by(token: token)
          return nil unless api_token
          return nil if api_token.expired?

          api_token.update(last_used_at: Time.current)
          api_token.user
        end

        def invalidate_all_tokens
          api_tokens.delete_all
        end
      end

      class ApiToken < ApplicationRecord
        belongs_to :user

        def expired?
          created_at < 1.year.ago
        end
      end

      class Api::ApplicationController < ActionController::API
        before_action :authenticate_with_token!

        private

        def authenticate_with_token!
          token = request.headers['Authorization']&.gsub(/^Bearer /, '')
          @current_user = User.authenticate_with_token(token)
          render json: { error: 'Unauthorized' }, status: :unauthorized unless @current_user
        end
      end

      # Client usage:
      # curl -H "Authorization: Bearer TOKEN" https://api.example.com/posts
    RUBY
  end
end

# Solution Functions
def solution_password_hashing
  puts CustomAuthExercise1.password_hashing
end

def solution_sessions_controller
  puts CustomAuthExercise3.authentication_controller
end

if __FILE__ == $0
  puts "===== CUSTOM AUTH EXERCISES ====="
  solution_password_hashing
end
