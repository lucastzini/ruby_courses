require_relative '../exercises'

describe 'MVC Basics Exercises' do
  describe 'Exercise 1: MVC Flow' do
    it 'has complete MVC flow' do
      flow = MVCBasicsExercise1.mvc_flow
      
      expect(flow).to include('User Request')
      expect(flow).to include('Router')
      expect(flow).to include('Controller')
      expect(flow).to include('Model')
      expect(flow).to include('View')
      expect(flow).to include('Response')
    end

    it 'has valid model example' do
      model = MVCBasicsExercise1.model_example
      
      expect(model).to include('class Article')
      expect(model).to include('validates :title')
      expect(model).to include('def preview')
      expect(model).to include('def published?')
    end

    it 'has valid controller example' do
      controller = MVCBasicsExercise1.controller_example
      
      expect(controller).to include('class ArticlesController')
      expect(controller).to include('def index')
      expect(controller).to include('def show')
      expect(controller).to include('def create')
      expect(controller).to include('article_params')
    end

    it 'has valid view example' do
      view = MVCBasicsExercise1.view_example
      
      expect(view).to include('@article.title')
      expect(view).to include('simple_format')
      expect(view).to include('published?')
      expect(view).to include('link_to')
    end
  end

  describe 'Exercise 2: CRUD Operations' do
    it 'has migrations and models example' do
      example = MVCBasicsExercise2.migrations_and_models
      
      expect(example).to include('rails generate model')
      expect(example).to include('create_table')
      expect(example).to include('validates')
      expect(example).to include('rails db:migrate')
    end

    it 'has all CRUD controller actions' do
      controller = MVCBasicsExercise2.controller_crud_actions
      
      expect(controller).to include('def index')
      expect(controller).to include('def show')
      expect(controller).to include('def new')
      expect(controller).to include('def create')
      expect(controller).to include('def edit')
      expect(controller).to include('def update')
      expect(controller).to include('def destroy')
    end

    it 'has form partial with error handling' do
      form = MVCBasicsExercise2.form_partial
      
      expect(form).to include('form_with')
      expect(form).to include('error_explanation')
      expect(form).to include('full_messages')
      expect(form).to include('f.submit')
    end
  end

  describe 'Exercise 3: Model Associations' do
    it 'has one-to-many associations' do
      models = MVCBasicsExercise3.associations_models
      
      expect(models).to include('has_many :posts')
      expect(models).to include('belongs_to :user')
      expect(models).to include('has_many :comments')
    end

    it 'has controller with associations' do
      controller = MVCBasicsExercise3.controller_with_associations
      
      expect(controller).to include('includes(:user)')
      expect(controller).to include('includes(:comments)')
      expect(controller).to include('current_user.posts.build')
    end

    it 'has view displaying associations' do
      view = MVCBasicsExercise3.view_with_associations
      
      expect(view).to include('@post.user')
      expect(view).to include('@comments')
      expect(view).to include('comment.user.name')
    end
  end

  describe 'Exercise 4: Scopes and Queries' do
    it 'has defined scopes' do
      scopes = MVCBasicsExercise4.scopes_and_queries
      
      expect(scopes).to include('scope :published')
      expect(scopes).to include('scope :recent')
      expect(scopes).to include('scope :by_user')
    end

    it 'has class methods for queries' do
      scopes = MVCBasicsExercise4.scopes_and_queries
      
      expect(scopes).to include('def self.search')
      expect(scopes).to include('def self.this_week')
    end

    it 'has chainable scopes' do
      scopes = MVCBasicsExercise4.scopes_and_queries
      
      expect(scopes).to include('Post.published.recent')
      expect(scopes).to include('Post.by_user')
    end

    it 'has complex queries' do
      queries = MVCBasicsExercise4.complex_queries
      
      expect(queries).to include('group(:user_id)')
      expect(queries).to include('left_joins(:comments)')
      expect(queries).to include('distinct')
    end
  end

  describe 'Exercise 5: Filters and Authentication' do
    it 'has before_action filters' do
      filters = MVCBasicsExercise5.before_action_filters
      
      expect(filters).to include('before_action :authenticate_user!')
      expect(filters).to include('before_action :set_post')
      expect(filters).to include('before_action :authorize_user!')
    end

    it 'has private filter methods' do
      filters = MVCBasicsExercise5.before_action_filters
      
      expect(filters).to include('def set_post')
      expect(filters).to include('def authorize_user!')
      expect(filters).to include('Post.find(params[:id])')
    end

    it 'has Devise authentication setup' do
      devise = MVCBasicsExercise5.devise_authentication
      
      expect(devise).to include('devise :database_authenticatable')
      expect(devise).to include('authenticate_user!')
      expect(devise).to include('current_user')
    end
  end
end
