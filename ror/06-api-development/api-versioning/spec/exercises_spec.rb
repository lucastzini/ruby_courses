require_relative '../exercises'

describe 'API Versioning Exercises' do
  describe 'Exercise 1: Versioning Strategies' do
    it 'has URL-based versioning' do
      url = APIVersioningExercise1.url_based_versioning
      expect(url).to include('/api/v1/')
      expect(url).to include('/api/v2/')
      expect(url).to include('Api::V1::PostsController')
    end

    it 'has header-based versioning' do
      header = APIVersioningExercise1.header_based_versioning
      expect(header).to include('Accept:')
      expect(header).to include('vnd.myapp')
      expect(header).to include('api_version')
    end

    it 'has query parameter versioning' do
      query = APIVersioningExercise1.query_parameter_versioning
      expect(query).to include('params[:version]')
    end
  end

  describe 'Exercise 2: Backward Compatibility' do
    it 'has version-specific responses' do
      compat = APIVersioningExercise2.backward_compatibility
      expect(compat).to include('Api::V1::PostsController')
      expect(compat).to include('Api::V2::PostsController')
    end

    it 'has deprecation headers' do
      compat = APIVersioningExercise2.backward_compatibility
      expect(compat).to include('Deprecation')
      expect(compat).to include('Sunset')
      expect(compat).to include('successor-version')
    end

    it 'has versioning strategy' do
      strategy = APIVersioningExercise2.versioning_strategy
      expect(strategy).to include('When to create new version')
      expect(strategy).to include('Backward compatible')
    end
  end

  describe 'Exercise 3: Shared Code' do
    it 'has shared base controller' do
      shared = APIVersioningExercise3.shared_code_between_versions
      expect(shared).to include('Api::BaseController')
      expect(shared).to include('authenticate_api_user!')
      expect(shared).to include('paginate')
    end

    it 'inherits from base controller' do
      shared = APIVersioningExercise3.shared_code_between_versions
      expect(shared).to include('< Api::BaseController')
    end
  end
end
