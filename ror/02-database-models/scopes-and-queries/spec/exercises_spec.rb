require_relative '../exercises'

describe 'Scopes & Queries Exercises' do
  describe 'Exercise 1: Basic Scopes' do
    it 'has scope definitions' do
      scopes = ScopesExercise1.basic_scopes
      expect(scopes).to include('scope :published')
      expect(scopes).to include('scope :recent')
      expect(scopes).to include('scope :by_user')
    end

    it 'has scope with parameter' do
      scopes = ScopesExercise1.basic_scopes
      expect(scopes).to include('->(user_id)')
    end

    it 'has chainable class method' do
      scopes = ScopesExercise1.basic_scopes
      expect(scopes).to include('def self.search')
      expect(scopes).to include('def self.featured')
    end

    it 'has scope chaining' do
      scopes = ScopesExercise1.basic_scopes
      expect(scopes).to include('Post.published.recent')
    end
  end

  describe 'Exercise 2: Complex Queries' do
    it 'has grouped queries' do
      queries = ScopesExercise2.complex_queries
      expect(queries).to include('group(:user_id)')
    end

    it 'has joined queries with having' do
      queries = ScopesExercise2.complex_queries
      expect(queries).to include('joins(:comments)')
      expect(queries).to include('having')
    end

    it 'has subquery example' do
      queries = ScopesExercise2.complex_queries
      expect(queries).to include('Comment.select')
      expect(queries).to include('distinct')
    end

    it 'has eager loading' do
      loading = ScopesExercise2.eager_loading
      expect(loading).to include('includes(:user)')
      expect(loading).to include('N+1')
      expect(loading).to include('joins(:user)')
    end

    it 'has pluck example' do
      picking = ScopesExercise2.pluck_and_pick
      expect(picking).to include('pluck')
      expect(picking).to include('map(&:title)')
    end
  end

  describe 'Exercise 3: Ordering & Pagination' do
    it 'has ordering scopes' do
      ordering = ScopesExercise3.ordering_and_pagination
      expect(ordering).to include('order(created_at: :desc)')
      expect(ordering).to include('order(title: :asc)')
    end

    it 'has pagination' do
      pagination = ScopesExercise3.ordering_and_pagination
      expect(pagination).to include('paginate')
      expect(pagination).to include('page(params[:page])')
    end

    it 'has limit and offset' do
      pagination = ScopesExercise3.ordering_and_pagination
      expect(pagination).to include('limit(10)')
      expect(pagination).to include('offset(20)')
    end
  end

  describe 'Exercise 4: Calculated Fields' do
    it 'has counter_cache' do
      counter = ScopesExercise4.calculated_fields
      expect(counter).to include('counter_cache: true')
      expect(counter).to include('posts_count')
    end

    it 'has aggregate queries' do
      aggregate = ScopesExercise4.aggregate_queries
      expect(aggregate).to include('sum(:views)')
      expect(aggregate).to include('average(:rating)')
      expect(aggregate).to include('minimum')
      expect(aggregate).to include('maximum')
    end
  end
end
