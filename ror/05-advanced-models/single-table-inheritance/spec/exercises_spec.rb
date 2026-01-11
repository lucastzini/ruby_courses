require_relative '../exercises'

describe 'Single Table Inheritance Exercises' do
  describe 'Exercise 1: STI Basic Setup' do
    it 'has type column' do
      sti = STIExercise1.sti_basic_setup
      expect(sti).to include('t.string :type')
      expect(sti).to include('class Vehicle')
    end

    it 'has subclasses' do
      sti = STIExercise1.sti_basic_setup
      expect(sti).to include('class Car < Vehicle')
      expect(sti).to include('class Truck < Vehicle')
    end

    it 'has callbacks and scopes' do
      callbacks = STIExercise1.sti_callbacks_and_scopes
      expect(callbacks).to include('before_create')
      expect(callbacks).to include('after_create')
      expect(callbacks).to include('scope :by_type')
    end
  end

  describe 'Exercise 2: Polymorphic vs STI' do
    it 'compares STI and polymorphic' do
      compare = STIExercise2.sti_polymorphic_vs_sti
      expect(compare).to include('STI')
      expect(compare).to include('Polymorphic')
    end

    it 'has STI with associations' do
      assoc = STIExercise2.sti_with_associations
      expect(assoc).to include('has_many :vehicles')
      expect(assoc).to include("where(type: 'Car')")
    end
  end

  describe 'Exercise 3: Best Practices' do
    it 'has best practices' do
      best = STIExercise3.sti_best_practices
      expect(best).to include('attr_readonly :type')
      expect(best).to include('Best practices')
    end

    it 'shows problems to avoid' do
      problems = STIExercise3.sti_best_practices
      expect(problems).to include('Problems to avoid')
    end
  end
end
