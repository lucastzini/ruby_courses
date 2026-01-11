require_relative '../exercises'

describe 'Integration Tests Exercises' do
  describe 'Exercise 1: Capybara Setup' do
    it 'has capybara gem' do
      setup = IntegrationTestExercise1.capybara_setup
      expect(setup).to include("gem 'capybara'")
      expect(setup).to include('feature "')
      expect(setup).to include('scenario "')
    end

    it 'has capybara interactions' do
      interactions = IntegrationTestExercise1.capybara_interactions
      expect(interactions).to include('visit posts_path')
      expect(interactions).to include('fill_in')
      expect(interactions).to include('click_button')
      expect(interactions).to include('expect(page)')
    end
  end

  describe 'Exercise 2: User Flows' do
    it 'has user flow testing' do
      flow = IntegrationTestExercise2.integration_user_flow
      expect(flow).to include('Sign up')
      expect(flow).to include('Create post')
      expect(flow).to include('Edit post')
    end

    it 'has JavaScript testing' do
      js = IntegrationTestExercise2.javascript_integration_test
      expect(js).to include('js: true')
      expect(js).to include('AJAX')
    end
  end

  describe 'Exercise 3: Best Practices' do
    it 'has page objects' do
      best = IntegrationTestExercise3.integration_test_best_practices
      expect(best).to include('class PostPage')
      expect(best).to include('def create_post')
    end

    it 'has best practices tips' do
      best = IntegrationTestExercise3.integration_test_best_practices
      expect(best).to include('Best practices')
      expect(best).to include('Avoid sleeping')
    end
  end
end
