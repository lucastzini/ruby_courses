require_relative '../exercises'

describe 'Validations Exercises' do
  describe 'Exercise 1: Presence Validations' do
    it 'has presence validators' do
      validations = ValidationsExercise1.presence_validations
      expect(validations).to include('validates :name, presence: true')
      expect(validations).to include('validates :email, presence: true')
    end

    it 'has custom error message' do
      validations = ValidationsExercise1.presence_validations
      expect(validations).to include('message:')
    end

    it 'has length validations' do
      validations = ValidationsExercise1.length_validations
      expect(validations).to include('length: { minimum: 8 }')
      expect(validations).to include('length: { maximum: 50 }')
    end

    it 'has uniqueness validations' do
      validations = ValidationsExercise1.uniqueness_validations
      expect(validations).to include('validates :email, uniqueness: true')
      expect(validations).to include('case_sensitive: false')
      expect(validations).to include('scope: :blog_id')
    end
  end

  describe 'Exercise 2: Custom Validations' do
    it 'has custom validate methods' do
      validations = ValidationsExercise2.custom_validations
      expect(validations).to include('validate :published_at_is_in_future')
      expect(validations).to include('validate :content_not_spam')
    end

    it 'uses errors.add' do
      validations = ValidationsExercise2.custom_validations
      expect(validations).to include('errors.add')
    end

    it 'has custom validator class' do
      validator = ValidationsExercise2.custom_validator_class
      expect(validator).to include('class URLValidator')
      expect(validator).to include('validates_with URLValidator')
    end
  end

  describe 'Exercise 3: Conditional Validations' do
    it 'has if conditions' do
      validations = ValidationsExercise3.conditional_validations
      expect(validations).to include('if: :published?')
    end

    it 'has unless conditions' do
      validations = ValidationsExercise3.conditional_validations
      expect(validations).to include('unless: :published?')
    end

    it 'has on: :create and on: :update' do
      validations = ValidationsExercise3.conditional_validations
      expect(validations).to include('on: :create')
      expect(validations).to include('on: :update')
    end

    it 'has numericality validations' do
      validations = ValidationsExercise3.numericality_validations
      expect(validations).to include('greater_than: 0')
      expect(validations).to include('only_integer: true')
    end
  end

  describe 'Exercise 4: Association Validations' do
    it 'has validates with presence for associations' do
      validations = ValidationsExercise4.association_validations
      expect(validations).to include('validates :user, presence: true')
      expect(validations).to include('validates :user_id, presence: true')
    end

    it 'has validates_associated' do
      validations = ValidationsExercise4.association_validations
      expect(validations).to include('validates_associated :comments')
    end

    it 'has inclusion validations' do
      validations = ValidationsExercise4.inclusion_validations
      expect(validations).to include('inclusion:')
      expect(validations).to include('draft')
      expect(validations).to include('published')
      expect(validations).to include('archived')
    end
  end

  describe 'Exercise 5: Validation Callbacks' do
    it 'has before_validation callbacks' do
      callbacks = ValidationsExercise5.validation_callbacks
      expect(callbacks).to include('before_validation :downcase_email')
      expect(callbacks).to include('before_validation :generate_slug')
    end

    it 'has after_validation callbacks' do
      callbacks = ValidationsExercise5.validation_callbacks
      expect(callbacks).to include('after_validation :log_errors')
    end
  end

  describe 'Exercise 6: Database Constraints' do
    it 'has database NOT NULL constraints' do
      constraints = ValidationsExercise6.database_constraints
      expect(constraints).to include('null: false')
    end

    it 'has database UNIQUE constraints' do
      constraints = ValidationsExercise6.database_constraints
      expect(constraints).to include('unique: true')
    end

    it 'has validation error handling' do
      handling = ValidationsExercise6.validation_error_handling
      expect(handling).to include('if @user.save')
      expect(handling).to include('@user.errors')
      expect(handling).to include('render :new')
    end
  end
end
