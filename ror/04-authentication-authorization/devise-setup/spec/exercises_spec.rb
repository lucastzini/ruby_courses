require_relative '../exercises'

describe 'Devise Setup Exercises' do
  describe 'Exercise 1: Devise Installation' do
    it 'has devise gem' do
      install = DeviseExercise1.devise_installation
      expect(install).to include("gem 'devise'")
    end

    it 'has devise user model generation' do
      install = DeviseExercise1.devise_installation
      expect(install).to include('devise User')
    end

    it 'has devise modules' do
      model = DeviseExercise1.devise_user_model
      expect(model).to include(':database_authenticatable')
      expect(model).to include(':registerable')
      expect(model).to include(':recoverable')
      expect(model).to include(':rememberable')
      expect(model).to include(':validatable')
    end

    it 'has devise controller integration' do
      controller = DeviseExercise1.devise_controller_integration
      expect(controller).to include('authenticate_user!')
      expect(controller).to include('user_signed_in?')
      expect(controller).to include('current_user')
    end
  end

  describe 'Exercise 2: Routes & Views' do
    it 'has devise routes' do
      routes = DeviseExercise2.devise_routes
      expect(routes).to include('devise_for :users')
      expect(routes).to include('new_user_session_path')
    end

    it 'has devise views' do
      views = DeviseExercise2.devise_views_customization
      expect(views).to include('form_with')
      expect(views).to include(':password_field')
    end
  end

  describe 'Exercise 3: Confirmation & Custom Controllers' do
    it 'has confirmable module' do
      confirm = DeviseExercise3.devise_confirmable
      expect(confirm).to include(':confirmable')
      expect(confirm).to include('confirmation_token')
    end

    it 'has custom sessions controller' do
      custom = DeviseExercise3.devise_custom_controller
      expect(custom).to include('Devise::SessionsController')
      expect(custom).to include('def create')
    end
  end

  describe 'Exercise 4: Security Features' do
    it 'has lockable module' do
      security = DeviseExercise4.devise_security_features
      expect(security).to include(':lockable')
      expect(security).to include(':trackable')
    end

    it 'has timeout configuration' do
      security = DeviseExercise4.devise_security_features
      expect(security).to include('timeout_in')
      expect(security).to include('stretches')
    end
  end
end
