require_relative '../exercises'

describe 'Counter Cache Exercises' do
  describe 'Exercise 1: Basic Counter Cache' do
    it 'has counter_cache option' do
      basic = CounterCacheExercise1.basic_counter_cache
      expect(basic).to include('counter_cache: true')
      expect(basic).to include('posts_count')
    end

    it 'has counter_cache with conditions' do
      conditional = CounterCacheExercise1.counter_cache_with_conditions
      expect(conditional).to include('published_posts_count')
    end
  end

  describe 'Exercise 2: Has Many Through' do
    it 'has through association counter' do
      through = CounterCacheExercise2.has_many_through_counter_cache
      expect(through).to include('has_many :comments, through: :posts')
      expect(through).to include('update_comments_count')
    end

    it 'has polymorphic counter cache' do
      poly = CounterCacheExercise2.polymorphic_counter_cache
      expect(poly).to include('as: :likeable')
      expect(poly).to include('polymorphic: true')
      expect(poly).to include('increment_counter')
    end
  end

  describe 'Exercise 3: Reset & Performance' do
    it 'has reset_counters' do
      reset = CounterCacheExercise3.reset_counter_cache
      expect(reset).to include('reset_counters')
    end

    it 'has performance comparison' do
      perf = CounterCacheExercise3.counter_cache_performance
      expect(perf).to include('N + 1')
      expect(perf).to include('SLOW')
      expect(perf).to include('FAST')
    end
  end
end
