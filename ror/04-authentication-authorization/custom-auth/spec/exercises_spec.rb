require_relative '../exercises'

describe 'Custom Authentication Exercises' do
  describe 'Exercise 1: Password Hashing' do
    it 'has password hashing' do
      hashing = CustomAuthExercise1.password_hashing
      expect(hashing).to include('BCrypt::Password')
      expect(hashing).to include('password_digest')
      expect(hashing).to include('authenticate')
    end

    it 'has password validations' do
      validations = CustomAuthExercise1.password_validations
      expect(validations).to include('validates :password')
      expect(validations).to include('password_confirmation')
      expect(validations).to include('minimum: 8')
    end
  end

  describe 'Exercise 2: Password Reset' do
    it 'has password reset tokens' do
      reset = CustomAuthExercise2.password_reset_tokens
      expect(reset).to include('generate_password_reset_token')
      expect(reset).to include('PasswordResetToken')
      expect(reset).to include('expires_at')
    end

    it 'has token validation' do
      reset = CustomAuthExercise2.password_reset_tokens
      expect(reset).to include('reset_password_with_token')
    end
  end

  describe 'Exercise 3: Authentication Controller' do
    it 'has SessionsController' do
      controller = CustomAuthExercise3.authentication_controller
      expect(controller).to include('SessionsController')
      expect(controller).to include('def create')
      expect(controller).to include('reset_session')
    end

    it 'has before_action filters' do
      filters = CustomAuthExercise3.authentication_filters
      expect(filters).to include('require_login')
      expect(filters).to include('before_action')
      expect(filters).to include('logged_in?')
    end
  end

  describe 'Exercise 4: API Token Auth' do
    it 'has API token generation' do
      api = CustomAuthExercise4.api_token_auth
      expect(api).to include('generate_api_token')
      expect(api).to include('authenticate_with_token')
      expect(api).to include('ApiToken')
    end

    it 'has token expiration' do
      api = CustomAuthExercise4.api_token_auth
      expect(api).to include('expired?')
      expect(api).to include('1.year.ago')
    end
  end
end
