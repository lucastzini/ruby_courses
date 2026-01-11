require_relative '../exercises'

describe 'Serializers Exercises' do
  describe 'Exercise 1: Serializer Gems' do
    it 'has AMS setup' do
      ams = SerializersExercise1.active_model_serializers
      expect(ams).to include("gem 'active_model_serializers'")
      expect(ams).to include('PostSerializer < ActiveModel::Serializer')
      expect(ams).to include('attributes :id, :title')
    end

    it 'has fast_jsonapi' do
      fast = SerializersExercise1.fast_jsonapi
      expect(fast).to include("gem 'fast_jsonapi'")
      expect(fast).to include('FastJsonapi::ObjectSerializer')
    end
  end

  describe 'Exercise 2: Custom Serialization' do
    it 'has conditional attributes' do
      custom = SerializersExercise2.custom_serialization
      expect(custom).to include('attribute :admin_notes, if:')
      expect(custom).to include('is_admin?')
    end

    it 'has nested serializers' do
      nested = SerializersExercise2.nested_serializers
      expect(nested).to include('CommentWithRepliesSerializer')
      expect(nested).to include('has_many :replies')
    end
  end

  describe 'Exercise 3: Performance & Errors' do
    it 'has performance optimization' do
      perf = SerializersExercise3.serializer_performance
      expect(perf).to include('includes(:user, :comments)')
      expect(perf).to include('cache_options')
      expect(perf).to include('N+1')
    end

    it 'has error serialization' do
      errors = SerializersExercise3.error_serialization
      expect(errors).to include('ErrorSerializer')
      expect(errors).to include('format_errors')
    end
  end
end
