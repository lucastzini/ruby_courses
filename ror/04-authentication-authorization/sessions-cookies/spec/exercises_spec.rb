require_relative '../exercises'

describe 'Sessions & Cookies Exercises' do
  describe 'Exercise 1: Session Basics' do
    it 'has session assignment' do
      sessions = SessionsExercise1.session_basics
      expect(sessions).to include('session[:user_id]')
    end

    it 'has session deletion' do
      sessions = SessionsExercise1.session_basics
      expect(sessions).to include('session[:user_id] = nil')
      expect(sessions).to include('session.delete')
    end

    it 'has storage options' do
      storage = SessionsExercise1.session_storage_options
      expect(storage).to include('cookie_store')
      expect(storage).to include('cache_store')
      expect(storage).to include('active_record_store')
    end

    it 'has session security' do
      storage = SessionsExercise1.session_storage_options
      expect(storage).to include('secure: true')
      expect(storage).to include('httponly: true')
    end
  end

  describe 'Exercise 2: Cookies' do
    it 'has cookie setting' do
      cookies = SessionsExercise2.cookie_handling
      expect(cookies).to include('cookies[:theme]')
      expect(cookies).to include('expires:')
    end

    it 'has encrypted cookies' do
      cookies = SessionsExercise2.cookie_handling
      expect(cookies).to include('cookies.encrypted')
    end

    it 'has remember_me' do
      remember = SessionsExercise2.remember_me_functionality
      expect(remember).to include('remember_digest')
      expect(remember).to include('SecureRandom')
      expect(remember).to include('User.digest')
    end
  end

  describe 'Exercise 3: Current User & Security' do
    it 'has current_user helper' do
      helper = SessionsExercise3.current_user_helper
      expect(helper).to include('helper_method :current_user')
      expect(helper).to include('logged_in?')
    end

    it 'has require_login filter' do
      helper = SessionsExercise3.current_user_helper
      expect(helper).to include('require_login')
      expect(helper).to include('before_action')
    end

    it 'has reset_session' do
      security = SessionsExercise3.session_security
      expect(security).to include('reset_session')
    end

    it 'has CSRF protection' do
      security = SessionsExercise3.session_security
      expect(security).to include('same_site:')
    end
  end

  describe 'Exercise 4: Multi-Factor Auth' do
    it 'has MFA implementation' do
      mfa = SessionsExercise4.multi_factor_auth
      expect(mfa).to include('mfa_enabled?')
      expect(mfa).to include('pending_mfa_user_id')
      expect(mfa).to include('mfa_code')
    end

    it 'has code verification' do
      mfa = SessionsExercise4.multi_factor_auth
      expect(mfa).to include('verify_code')
      expect(mfa).to include('BCrypt::Password')
    end
  end
end
