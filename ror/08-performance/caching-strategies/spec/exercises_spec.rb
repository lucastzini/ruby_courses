require_relative '../exercises'

describe 'Caching Strategies Exercises' do
  describe 'Exercise 1: Page & Action Caching' do
    it 'has page caching' do
      page = CachingExercise1.page_caching
      expect(page).to include('caches_page')
      expect(page).to include('expire_page')
    end

    it 'has HTTP caching headers' do
      action = CachingExercise1.action_caching
      expect(action).to include('expires_in')
      expect(action).to include('fresh_when')
    end
  end

  describe 'Exercise 2: Fragment Caching' do
    it 'has fragment cache' do
      fragment = CachingExercise2.fragment_caching
      expect(fragment).to include('<%= cache')
      expect(fragment).to include('do %>')
    end

    it 'has collection caching' do
      collection = CachingExercise2.collection_caching
      expect(collection).to include('cache(post)')
      expect(collection).to include('render @posts')
    end
  end

  describe 'Exercise 3: Cache Store & Expiration' do
    it 'has cache store options' do
      store = CachingExercise3.rails_cache_store
      expect(store).to include(':mem_cache_store')
      expect(store).to include(':redis_store')
      expect(store).to include('Rails.cache')
    end

    it 'has expiration strategies' do
      expiration = CachingExercise3.cache_expiration
      expect(expiration).to include('expires_in')
      expect(expiration).to include('after_update')
      expect(expiration).to include('increment!')
    end
  end
end
