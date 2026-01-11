require_relative '../exercises'

describe 'Callbacks & Hooks Exercises' do
  describe 'Exercise 1: Lifecycle Callbacks' do
    it 'has before_create callback' do
      callbacks = CallbacksExercise1.lifecycle_callbacks
      expect(callbacks).to include('before_create :set_defaults')
    end

    it 'has before_save callback' do
      callbacks = CallbacksExercise1.lifecycle_callbacks
      expect(callbacks).to include('before_save :validate_state')
    end

    it 'has after_create callback' do
      callbacks = CallbacksExercise1.lifecycle_callbacks
      expect(callbacks).to include('after_create :send_notification')
    end

    it 'has before_destroy callback' do
      callbacks = CallbacksExercise1.lifecycle_callbacks
      expect(callbacks).to include('before_destroy')
    end

    it 'has conditional callbacks' do
      conditions = CallbacksExercise1.callback_conditions
      expect(conditions).to include('if: :title_changed?')
      expect(conditions).to include('unless:')
    end

    it 'has halt execution' do
      halt = CallbacksExercise1.halt_execution
      expect(halt).to include('throw :abort')
    end
  end

  describe 'Exercise 2: Association Callbacks' do
    it 'has dependent destroy' do
      assoc = CallbacksExercise2.association_callbacks
      expect(assoc).to include('dependent: :destroy')
      expect(assoc).to include('dependent: :nullify')
    end

    it 'has after_commit callback' do
      transactions = CallbacksExercise2.transaction_callbacks
      expect(transactions).to include('after_commit')
      expect(transactions).to include('after_rollback')
    end
  end

  describe 'Exercise 3: Custom Callbacks' do
    it 'has define_callbacks' do
      custom = CallbacksExercise3.custom_callbacks
      expect(custom).to include('define_callbacks')
      expect(custom).to include('run_callbacks')
    end

    it 'has observer pattern' do
      observer = CallbacksExercise3.observer_pattern
      expect(observer).to include('after_create')
      expect(observer).to include('after_update')
    end
  end

  describe 'Exercise 4: Best Practices' do
    it 'lists callback best practices' do
      practices = CallbacksExercise4.callback_best_practices
      expect(practices.length).to be >= 9
      expect(practices.join).to include('simple')
      expect(practices.join).to include('service objects')
      expect(practices.join).to include('after_commit')
    end

    it 'shows anti-patterns and solutions' do
      anti = CallbacksExercise4.anti_patterns
      expect(anti).to include('ANTI-PATTERN')
      expect(anti).to include('BETTER')
      expect(anti).to include('PublishPostService')
    end
  end
end
