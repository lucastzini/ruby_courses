require_relative '../exercises'

describe 'Model Specs Exercises' do
  describe 'Exercise 1: Validations & Associations' do
    it 'has validation matchers' do
      validations = ModelSpecExercise1.model_validations_spec
      expect(validations).to include('validate_presence_of')
      expect(validations).to include('validate_length_of')
      expect(validations).to include('validate_uniqueness_of')
    end

    it 'has association matchers' do
      associations = ModelSpecExercise1.model_associations_spec
      expect(associations).to include('belong_to(:user)')
      expect(associations).to include('have_many(:comments)')
      expect(associations).to include('through(:taggings)')
    end
  end

  describe 'Exercise 2: Scopes & Callbacks' do
    it 'has scope testing' do
      scopes = ModelSpecExercise2.model_scopes_spec
      expect(scopes).to include('Post.published')
      expect(scopes).to include('describe ".published"')
    end

    it 'has callback testing' do
      callbacks = ModelSpecExercise2.model_callbacks_spec
      expect(callbacks).to include('before_save')
      expect(callbacks).to include('after_create')
      expect(callbacks).to include('before_destroy')
    end
  end

  describe 'Exercise 3: Custom Methods' do
    it 'has custom method testing' do
      methods = ModelSpecExercise3.model_custom_methods_spec
      expect(methods).to include('#published?')
      expect(methods).to include('#excerpt')
      expect(methods).to include('describe "#word_count"')
    end
  end
end
