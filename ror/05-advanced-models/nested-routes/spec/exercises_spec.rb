require_relative '../exercises'

describe 'Nested Routes Exercises' do
  describe 'Exercise 1: Basic Nested Routes' do
    it 'has nested resources' do
      basic = NestedRoutesExercise1.basic_nested_routes
      expect(basic).to include('resources :posts do')
      expect(basic).to include('resources :comments')
    end

    it 'has nested controllers' do
      controllers = NestedRoutesExercise1.nested_controllers
      expect(controllers).to include('params[:post_id]')
      expect(controllers).to include('set_post')
      expect(controllers).to include('@post.comments')
    end
  end

  describe 'Exercise 2: Multiple Levels & Shallow Nesting' do
    it 'has multiple nesting levels' do
      multiple = NestedRoutesExercise2.multiple_nesting_levels
      expect(multiple).to include('user_post_comments_path')
    end

    it 'has shallow nesting' do
      shallow = NestedRoutesExercise2.shallow_nesting
      expect(shallow).to include('shallow: true')
      expect(shallow).to include("only: [:index, :new, :create]")
    end
  end

  describe 'Exercise 3: Scoping & Optional Nesting' do
    it 'has nested scoping' do
      scoping = NestedRoutesExercise3.nested_scoping
      expect(scoping).to include('@post.comments.find')
      expect(scoping).to include('prevents access')
    end

    it 'has optional nesting' do
      optional = NestedRoutesExercise3.optional_nested_routes
      expect(optional).to include('resource :profile')
      expect(optional).to include('resource :picture')
    end
  end

  describe 'Exercise 4: Member & Collection Routes' do
    it 'has member routes' do
      member = NestedRoutesExercise4.member_collection_routes
      expect(member).to include('member do')
      expect(member).to include('post :approve')
    end

    it 'has collection routes' do
      member = NestedRoutesExercise4.member_collection_routes
      expect(member).to include('collection do')
      expect(member).to include('delete :spam')
    end
  end
end
