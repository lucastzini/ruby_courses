require_relative '../exercises'

describe 'Error Handling Exercises' do
  describe 'Exercise 1: Error Messages' do
    it 'has error messages method' do
      errors = ErrorHandlingExercise1.error_messages
      expect(errors).to include('errors.messages')
      expect(errors).to include('full_messages')
    end

    it 'has error checking' do
      checking = ErrorHandlingExercise1.error_checking
      expect(checking).to include('errors.any?')
      expect(checking).to include('errors.each')
      expect(checking).to include('errors.count')
    end
  end

  describe 'Exercise 2: Form Errors in Views' do
    it 'has error explanation div' do
      view = ErrorHandlingExercise2.form_errors_in_views
      expect(view).to include('error_explanation')
      expect(view).to include('full_messages')
    end

    it 'has error helper' do
      helper = ErrorHandlingExercise2.error_helper
      expect(helper).to include('error_messages_for')
      expect(helper).to include('field_with_errors')
    end
  end

  describe 'Exercise 3: Custom Error Messages' do
    it 'has custom error messages' do
      custom = ErrorHandlingExercise3.custom_error_messages
      expect(custom).to include('config/locales')
      expect(custom).to include('activerecord:')
      expect(custom).to include('errors:')
    end

    it 'has nested errors' do
      nested = ErrorHandlingExercise3.nested_errors
      expect(nested).to include('validates_associated')
      expect(nested).to include('comments.body')
    end
  end

  describe 'Exercise 4: Controller & API Errors' do
    it 'has controller error handling' do
      controller = ErrorHandlingExercise4.controller_error_handling
      expect(controller).to include('@post.save')
      expect(controller).to include('render :new')
      expect(controller).to include('status: :unprocessable_entity')
    end

    it 'has API error responses' do
      api = ErrorHandlingExercise4.api_error_responses
      expect(api).to include('render json:')
      expect(api).to include('errors:')
      expect(api).to include('unprocessable_entity')
    end
  end
end
