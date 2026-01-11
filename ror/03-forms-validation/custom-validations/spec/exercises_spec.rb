require_relative '../exercises'

describe 'Custom Validations Exercises' do
  describe 'Exercise 1: Custom Validate Methods' do
    it 'has custom validate method' do
      custom = CustomValidationsExercise1.custom_validate_method
      expect(custom).to include('validate :body_longer_than_title')
      expect(custom).to include('errors.add')
    end

    it 'has custom validator class' do
      validator = CustomValidationsExercise1.custom_validator_class
      expect(validator).to include('ActiveModel::Validator')
      expect(validator).to include('validates_with UrlValidator')
    end

    it 'has validator with options' do
      options = CustomValidationsExercise1.validator_with_options
      expect(options).to include('EachValidator')
      expect(options).to include('options[:in]')
    end
  end

  describe 'Exercise 2: Conditional Validation' do
    it 'has if conditions' do
      conditional = CustomValidationsExercise2.conditional_validation
      expect(conditional).to include('if: :published?')
    end

    it 'has unless conditions' do
      conditional = CustomValidationsExercise2.conditional_validation
      expect(conditional).to include('unless: :draft?')
    end

    it 'has proc conditions' do
      conditional = CustomValidationsExercise2.conditional_validation
      expect(conditional).to include('proc { |s|')
    end

    it 'has cross-attribute validation' do
      cross = CustomValidationsExercise2.cross_attribute_validation
      expect(cross).to include('password_confirmation_matches')
      expect(cross).to include('email_not_same_as_username')
    end
  end

  describe 'Exercise 3: Association Validation' do
    it 'has validates_associated' do
      assoc = CustomValidationsExercise3.association_validation
      expect(assoc).to include('validates_associated :comments')
    end

    it 'has scoped uniqueness' do
      unique = CustomValidationsExercise3.uniqueness_scoped
      expect(unique).to include('scope: :user_id')
      expect(unique).to include('case_sensitive: false')
      expect(unique).to include('allow_nil: true')
    end
  end

  describe 'Exercise 4: Format & Numeric Validation' do
    it 'has regex format validation' do
      regex = CustomValidationsExercise4.regex_validation
      expect(regex).to include('format: { with: /')
      expect(regex).to include('allow_blank: true')
    end

    it 'has numeric validation' do
      numeric = CustomValidationsExercise4.numeric_validation
      expect(numeric).to include('numericality:')
      expect(numeric).to include('greater_than: 0')
      expect(numeric).to include('only_integer: true')
    end
  end

  describe 'Exercise 5: Error Messages & Groups' do
    it 'has custom error messages' do
      messages = CustomValidationsExercise5.validation_error_messages
      expect(messages).to include('message:')
      expect(messages).to include('too_short')
      expect(messages).to include('too_long')
    end

    it 'has validation groups' do
      groups = CustomValidationsExercise5.validation_groups
      expect(groups).to include('on: :create')
      expect(groups).to include('on: :update_password')
      expect(groups).to include('valid?(:create)')
    end
  end
end
