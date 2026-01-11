require_relative '../exercises'

describe 'RSpec Basics Exercises' do
  describe 'Exercise 1: Setup & Structure' do
    it 'has rspec-rails gem' do
      setup = RSpecExercise1.rspec_setup_and_structure
      expect(setup).to include("gem 'rspec-rails'")
      expect(setup).to include('describe Post do')
      expect(setup).to include('it "')
    end

    it 'has context grouping' do
      context = RSpecExercise1.rspec_describe_context
      expect(context).to include('context "')
      expect(context).to include('describe Post do')
    end
  end

  describe 'Exercise 2: Matchers' do
    it 'has equality matchers' do
      matchers = RSpecExercise2.rspec_matchers
      expect(matchers).to include('expect(5).to eq(5)')
    end

    it 'has type matchers' do
      matchers = RSpecExercise2.rspec_matchers
      expect(matchers).to include('be_a(String)')
      expect(matchers).to include('be_an(Integer)')
    end

    it 'has string matchers' do
      matchers = RSpecExercise2.rspec_matchers
      expect(matchers).to include('include(')
      expect(matchers).to include('match(/')
    end

    it 'has let and subject' do
      subject_let = RSpecExercise2.rspec_subject_and_let
      expect(subject_let).to include('let(:')
      expect(subject_let).to include('subject(:')
    end
  end

  describe 'Exercise 3: Hooks & Shared Examples' do
    it 'has before and after hooks' do
      hooks = RSpecExercise3.rspec_hooks_and_before_after
      expect(hooks).to include('before(:')
      expect(hooks).to include('after(:')
    end

    it 'has shared examples' do
      shared = RSpecExercise3.rspec_shared_examples
      expect(shared).to include('shared_examples')
      expect(shared).to include('it_behaves_like')
    end
  end
end
