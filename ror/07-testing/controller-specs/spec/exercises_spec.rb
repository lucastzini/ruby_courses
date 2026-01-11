require_relative '../exercises'

describe 'Controller Specs Exercises' do
  describe 'Exercise 1: Basic Controller Testing' do
    it 'has GET request testing' do
      basics = ControllerSpecExercise1.controller_spec_basics
      expect(basics).to include('get :index')
      expect(basics).to include('render_template')
      expect(basics).to include('assigns(:posts)')
    end

    it 'has POST/PATCH/DELETE testing' do
      post_spec = ControllerSpecExercise1.controller_post_spec
      expect(post_spec).to include('post :create')
      expect(post_spec).to include('patch :update')
      expect(post_spec).to include('delete :destroy')
    end

    it 'has context for valid/invalid params' do
      post_spec = ControllerSpecExercise1.controller_post_spec
      expect(post_spec).to include('valid_attributes')
      expect(post_spec).to include('invalid_attributes')
    end
  end

  describe 'Exercise 2: Filters & Rendering' do
    it 'has filter testing' do
      filters = ControllerSpecExercise2.controller_filters_spec
      expect(filters).to include('before_action')
      expect(filters).to include('authorize_user!')
    end

    it 'has authentication testing' do
      filters = ControllerSpecExercise2.controller_filters_spec
      expect(filters).to include('authenticate_user!')
      expect(filters).to include('new_user_session_path')
    end

    it 'has rendering testing' do
      rendering = ControllerSpecExercise2.controller_rendering_spec
      expect(rendering).to include('format: :json')
      expect(rendering).to include('flash[:notice]')
    end
  end

  describe 'Exercise 3: Request Specs' do
    it 'has request spec setup' do
      requests = ControllerSpecExercise3.request_specs
      expect(requests).to include('describe "Posts API"')
      expect(requests).to include('get "/api/v1/posts"')
    end
  end
end
