require_relative '../exercises'

describe 'Routing & Controllers Exercises' do
  describe 'Exercise 1: RESTful Routes' do
    it 'has all 7 RESTful routes' do
      routes = RoutingExercise1.restful_routes
      
      expect(routes).to include('GET    /posts')
      expect(routes).to include('POST   /posts')
      expect(routes).to include('GET    /posts/:id')
      expect(routes).to include('PATCH  /posts/:id')
      expect(routes).to include('DELETE /posts/:id')
    end

    it 'has index, show, new, create, edit, update, destroy' do
      routes = RoutingExercise1.restful_routes
      
      expect(routes).to include('index')
      expect(routes).to include('show')
      expect(routes).to include('new')
      expect(routes).to include('create')
      expect(routes).to include('edit')
      expect(routes).to include('update')
      expect(routes).to include('destroy')
    end

    it 'provides testing method' do
      test_cmd = RoutingExercise1.test_routes
      expect(test_cmd).to include('rails routes')
    end
  end

  describe 'Exercise 2: Nested Resources' do
    it 'has nested resource definition' do
      nested = RoutingExercise2.nested_resources
      
      expect(nested).to include('resources :blogs')
      expect(nested).to include('resources :posts')
      expect(nested).to include('resources :comments')
    end

    it 'has controller handling nested context' do
      controller = RoutingExercise2.nested_controller
      
      expect(controller).to include('params[:blog_id]')
      expect(controller).to include('Blog.find')
      expect(controller).to include('@blog.posts')
    end

    it 'has view with nested links' do
      view = RoutingExercise2.nested_view_links
      
      expect(view).to include('[@blog, post]')
      expect(view).to include('edit_blog_post_path')
      expect(view).to include('new_blog_post_path')
    end
  end

  describe 'Exercise 3: Custom Routes' do
    it 'has member routes' do
      routes = RoutingExercise3.custom_routes
      
      expect(routes).to include('member do')
      expect(routes).to include(':publish')
      expect(routes).to include(':stats')
    end

    it 'has collection routes' do
      routes = RoutingExercise3.custom_routes
      
      expect(routes).to include('collection do')
      expect(routes).to include(':archived')
      expect(routes).to include(':bulk_delete')
    end

    it 'has custom controller actions' do
      controller = RoutingExercise3.custom_controller_actions
      
      expect(controller).to include('def publish')
      expect(controller).to include('def stats')
      expect(controller).to include('def archived')
      expect(controller).to include('def bulk_delete')
    end
  end

  describe 'Exercise 4: Strong Parameters' do
    it 'has basic strong parameters' do
      params = RoutingExercise4.strong_parameters
      
      expect(params).to include('params.require(:post)')
      expect(params).to include('permit(:title, :content)')
    end

    it 'has nested strong parameters' do
      params = RoutingExercise4.strong_parameters_nested
      
      expect(params).to include('category_ids: []')
      expect(params).to include('tags_attributes:')
      expect(params).to include(':_destroy')
    end

    it 'explains security benefits' do
      security = RoutingExercise4.strong_parameters_security
      
      expect(security).to include('Whitelist only permitted parameters')
      expect(security).to include('Prevent mass assignment vulnerabilities')
    end
  end

  describe 'Exercise 5: Namespaces' do
    it 'has namespaced routes' do
      routes = RoutingExercise5.namespaced_routes
      
      expect(routes).to include('namespace :admin')
      expect(routes).to include('/admin/users')
      expect(routes).to include('/admin/posts')
    end

    it 'has scoped routes' do
      routes = RoutingExercise5.scoped_routes
      
      expect(routes).to include("scope '/api/v1'")
      expect(routes).to include('/api/v1/posts')
    end

    it 'has admin controller in module' do
      controller = RoutingExercise5.admin_controller
      
      expect(controller).to include('module Admin')
      expect(controller).to include('class UsersController')
      expect(controller).to include('authenticate_admin!')
    end
  end

  describe 'Exercise 6: URL Constraints' do
    it 'has regex constraints' do
      constraints = RoutingExercise6.url_constraints
      
      expect(constraints).to include('constraints(id: /\\d+/)')
      expect(constraints).to include('constraints(format:')
    end

    it 'has custom constraint class' do
      constraint = RoutingExercise6.custom_constraints
      
      expect(constraint).to include('class AdminConstraint')
      expect(constraint).to include('def matches?(request)')
      expect(constraint).to include('user.admin?')
    end
  end
end
