require_relative '../exercises'

describe 'JSON:API Standard Exercises' do
  describe 'Exercise 1: JSON:API Structure' do
    it 'has data and attributes' do
      structure = JSONAPIExercise1.jsonapi_structure
      expect(structure).to include('"data":')
      expect(structure).to include('"attributes":')
      expect(structure).to include('"type":')
      expect(structure).to include('"id":')
    end

    it 'has relationships and included' do
      structure = JSONAPIExercise1.jsonapi_structure
      expect(structure).to include('"relationships":')
      expect(structure).to include('"included":')
    end

    it 'has error structure' do
      errors = JSONAPIExercise1.jsonapi_errors
      expect(errors).to include('"errors":')
      expect(errors).to include('"status":')
      expect(errors).to include('"code":')
      expect(errors).to include('"detail":')
    end
  end

  describe 'Exercise 2: Rails Serializers' do
    it 'has serializer setup' do
      gem = JSONAPIExercise2.jsonapi_rails_gem
      expect(gem).to include("gem 'jsonapi-rails'")
      expect(gem).to include('PostSerializer')
      expect(gem).to include('FastJsonapi')
    end

    it 'has relationships in serializer' do
      gem = JSONAPIExercise2.jsonapi_rails_gem
      expect(gem).to include('has_one :user')
      expect(gem).to include('has_many :comments')
    end

    it 'has sparse fieldsets' do
      sparse = JSONAPIExercise2.jsonapi_sparse_fieldsets
      expect(sparse).to include('fields[posts]')
      expect(sparse).to include('Sparse Fieldsets')
    end
  end

  describe 'Exercise 3: Pagination' do
    it 'has pagination links' do
      pagination = JSONAPIExercise3.jsonapi_pagination
      expect(pagination).to include('"links":')
      expect(pagination).to include('page[number]')
      expect(pagination).to include('page[size]')
    end

    it 'has meta information' do
      pagination = JSONAPIExercise3.jsonapi_pagination
      expect(pagination).to include('"meta":')
      expect(pagination).to include('total-count')
      expect(pagination).to include('total-pages')
    end
  end
end
