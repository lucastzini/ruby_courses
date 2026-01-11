require_relative '../exercises'

describe 'N+1 Queries Exercises' do
  describe 'Exercise 1: Identifying N+1' do
    it 'has N+1 bad example' do
      identify = NPlusOneExercise1.identifying_nplus_one
      expect(identify).to include('Post.all')
      expect(identify).to include('post.user.name')
      expect(identify).to include('BAD')
    end

    it 'has eager loading strategies' do
      strategies = NPlusOneExercise1.eager_loading_strategies
      expect(strategies).to include('includes(:user')
      expect(strategies).to include('joins(:user')
      expect(strategies).to include('preload(')
    end
  end

  describe 'Exercise 2: N+1 in Views' do
    it 'has bad template' do
      views = NPlusOneExercise2.nplus_one_in_views
      expect(views).to include('post.user.name')
      expect(views).to include('BAD')
    end

    it 'has counter_cache alternative' do
      counter = NPlusOneExercise2.counter_cache_instead_of_count
      expect(counter).to include('counter_cache: true')
      expect(counter).to include('comments_count')
    end
  end

  describe 'Exercise 3: Detection & Complex Cases' do
    it 'has bullet gem setup' do
      detection = NPlusOneExercise3.detecting_nplus_one_in_tests
      expect(detection).to include("gem 'bullet'")
      expect(detection).to include('Bullet.enable')
    end

    it 'has complex N+1 examples' do
      complex = NPlusOneExercise3.complex_nplus_one
      expect(complex).to include('followers.each')
      expect(complex).to include('eager load')
    end
  end
end
