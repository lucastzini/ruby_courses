require_relative '../exercises'

describe 'HelloRails Exercises' do
  describe 'Exercise 1: App Structure' do
    it 'knows basic Rails directories' do
      structure = HelloRailsExercise1.app_structure
      
      expect(structure).to include('app')
      expect(structure).to include('config')
      expect(structure).to include('db')
      expect(structure).to include('Gemfile')
      expect(structure).to include('config/routes.rb')
    end

    it 'explains app controllers directory' do
      structure = HelloRailsExercise1.app_structure
      expect(structure['app/controllers']).to match(/Request handlers|controllers/)
    end

    it 'explains app models directory' do
      structure = HelloRailsExercise1.app_structure
      expect(structure['app/models']).to match(/Database|models/)
    end
  end

  describe 'Exercise 2: Controller Generation' do
    it 'provides correct generate command' do
      cmd = HelloRailsExercise2.generate_command
      expect(cmd).to include('rails generate controller')
      expect(cmd).to include('Pages')
    end

    it 'has valid routes example' do
      routes = HelloRailsExercise2.routes_example
      expect(routes).to include("get 'pages/home'")
      expect(routes).to include("root")
    end

    it 'has valid controller template' do
      controller = HelloRailsExercise2.controller_template
      expect(controller).to include('class PagesController')
      expect(controller).to include('def home')
      expect(controller).to include('def about')
    end

    it 'has valid view template' do
      view = HelloRailsExercise2.view_template
      expect(view).to include('@title')
      expect(view).to include('link_to')
    end
  end

  describe 'Exercise 3: Dynamic Content' do
    it 'has controller with instance variables' do
      controller = HelloRailsExercise3.controller_with_data
      expect(controller).to include('@products')
      expect(controller).to include('@total_products')
    end

    it 'has products with correct structure' do
      controller = HelloRailsExercise3.controller_with_data
      expect(controller).to include(':id')
      expect(controller).to include(':name')
      expect(controller).to include(':price')
    end

    it 'has view with ERB tags' do
      view = HelloRailsExercise3.view_with_erb
      expect(view).to include('<%=')
      expect(view).to include('<% @products.each')
      expect(view).to include('%>')
    end

    it 'has view with conditionals' do
      view = HelloRailsExercise3.view_with_erb
      expect(view).to include('<ul>')
      expect(view).to include('link_to')
    end
  end

  describe 'Exercise 4: Links and Navigation' do
    it 'has link_to examples' do
      links = HelloRailsExercise4.link_examples
      expect(links).to include('link_to')
      expect(links).to include('_path')
    end

    it 'has various link types' do
      links = HelloRailsExercise4.link_examples
      expect(links).to include('root_path')
      expect(links).to include('product_path')
      expect(links).to match(/class:/)
      expect(links).to include(':delete')
    end

    it 'has layout with navigation' do
      layout = HelloRailsExercise4.layout_navigation
      expect(layout).to include('<nav>')
      expect(layout).to include('<%= yield %>')
      expect(layout).to include('link_to')
    end
  end

  describe 'Exercise 5: URL Parameters' do
    it 'has params example' do
      example = HelloRailsExercise5.params_example
      expect(example).to include('params[:')
      expect(example).to include('params[:q]')
      expect(example).to include('params[:id]')
    end

    it 'has routes with parameters' do
      routes = HelloRailsExercise5.routes_with_params
      expect(routes).to include(':id')
      expect(routes).to match(/get.*to:/)
    end

    it 'has view displaying params' do
      view = HelloRailsExercise5.view_with_params
      expect(view).to include('@query')
      expect(view).to include('@results')
      expect(view).to include('if @results.present?')
    end
  end

  describe 'Exercise 6: Multi-Page Application' do
    it 'provides multiple generate commands' do
      commands = HelloRailsExercise6.multi_controller_setup
      expect(commands.length).to be >= 3
      expect(commands[0]).to include('Pages')
    end

    it 'has complete routes setup' do
      routes = HelloRailsExercise6.complete_routes
      expect(routes).to include('root')
      expect(routes).to include('resources :products')
      expect(routes).to include('resources :blog_posts')
    end

    it 'has deployment steps' do
      steps = HelloRailsExercise6.deployment_steps
      expect(steps.length).to be >= 5
      expect(steps.join).to include('Procfile')
      expect(steps.join).to include('heroku')
      expect(steps.join).to include('git push')
    end
  end
end
