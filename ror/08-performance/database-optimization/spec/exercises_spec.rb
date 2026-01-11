require_relative '../exercises'

describe 'Database Optimization Exercises' do
  describe 'Exercise 1: Indexing' do
    it 'has index creation' do
      indexing = DatabaseOptimizationExercise1.database_indexing
      expect(indexing).to include('add_index')
      expect(indexing).to include('foreign_key')
      expect(indexing).to include('composite index')
    end

    it 'has index usage guidelines' do
      avoid = DatabaseOptimizationExercise1.avoid_indexes
      expect(avoid).to include('low cardinality')
      expect(avoid).to include('partial index')
      expect(avoid).to include('full-text search')
    end
  end

  describe 'Exercise 2: Query Optimization' do
    it 'has query optimization examples' do
      optimization = DatabaseOptimizationExercise2.query_optimization
      expect(optimization).to include('EXPLAIN')
      expect(optimization).to include('Bad: Using function')
      expect(optimization).to include('OR queries')
    end

    it 'has connection pooling' do
      pooling = DatabaseOptimizationExercise2.database_connection_pooling
      expect(pooling).to include('pool:')
      expect(pooling).to include('connection_pool')
    end
  end

  describe 'Exercise 3: Denormalization' do
    it 'has denormalization example' do
      denorm = DatabaseOptimizationExercise3.database_denormalization
      expect(denorm).to include('author_name')
      expect(denorm).to include('sync_author_name')
      expect(denorm).to include('before_save')
    end
  end
end
