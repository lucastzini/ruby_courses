require_relative '../exercises'

describe 'REST Principles Exercises' do
  describe 'Exercise 1: REST Fundamentals' do
    it 'has HTTP verbs' do
      fundamentals = RESTExercise1.rest_fundamentals
      expect(fundamentals).to include('GET')
      expect(fundamentals).to include('POST')
      expect(fundamentals).to include('PATCH')
      expect(fundamentals).to include('DELETE')
    end

    it 'has resource naming' do
      fundamentals = RESTExercise1.rest_fundamentals
      expect(fundamentals).to include('/api/posts')
      expect(fundamentals).to include('Use nouns, not verbs')
    end

    it 'has status codes' do
      fundamentals = RESTExercise1.rest_fundamentals
      expect(fundamentals).to include('200 OK')
      expect(fundamentals).to include('201 Created')
      expect(fundamentals).to include('400 Bad Request')
      expect(fundamentals).to include('404 Not Found')
    end

    it 'has REST resource controller' do
      controller = RESTExercise1.rest_resource_controller
      expect(controller).to include('Api::V1::PostsController')
      expect(controller).to include('def index')
      expect(controller).to include('def create')
      expect(controller).to include('render json:')
    end
  end

  describe 'Exercise 2: Content Negotiation' do
    it 'has content negotiation' do
      negotiation = RESTExercise2.content_negotiation
      expect(negotiation).to include('respond_to')
      expect(negotiation).to include('format.json')
      expect(negotiation).to include('Accept:')
    end

    it 'has pagination and filtering' do
      pagination = RESTExercise2.pagination_filtering
      expect(pagination).to include('page(params[:page])')
      expect(pagination).to include('params[:status]')
      expect(pagination).to include('params[:q]')
    end
  end

  describe 'Exercise 3: Nested Resources & Best Practices' do
    it 'has nested resources' do
      nested = RESTExercise3.nested_rest_resources
      expect(nested).to include('resources :comments')
      expect(nested).to include(':post_id')
    end

    it 'has REST best practices' do
      practices = RESTExercise3.rest_best_practices
      expect(practices).to include('Best practices')
      expect(practices).to include('Versionings')
      expect(practices).to include('HATEOAS')
    end
  end
end
