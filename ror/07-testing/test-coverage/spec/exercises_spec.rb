require_relative '../exercises'

describe 'Test Coverage Exercises' do
  describe 'Exercise 1: SimpleCov Setup' do
    it 'has simplecov gem' do
      setup = TestCoverageExercise1.coverage_setup_with_simplecov
      expect(setup).to include("gem 'simplecov'")
      expect(setup).to include('SimpleCov.start')
      expect(setup).to include('minimum_coverage')
    end

    it 'has coverage metrics' do
      metrics = TestCoverageExercise1.coverage_metrics
      expect(metrics).to include('Line Coverage')
      expect(metrics).to include('Branch Coverage')
      expect(metrics).to include('Method Coverage')
    end
  end

  describe 'Exercise 2: Coverage Targets' do
    it 'has coverage targets' do
      targets = TestCoverageExercise2.coverage_targets_and_priorities
      expect(targets).to include('Models')
      expect(targets).to include('Controllers')
      expect(targets).to include('Views')
    end

    it 'has coverage improvement strategies' do
      improvements = TestCoverageExercise2.coverage_improvements
      expect(improvements).to include('Improving coverage')
      expect(improvements).to include('SimpleCov')
      expect(improvements).to include('Codecov')
    end
  end

  describe 'Exercise 3: Uncovered Code Patterns' do
    it 'has uncovered pattern examples' do
      patterns = TestCoverageExercise3.uncovered_code_patterns
      expect(patterns).to include('Happy path')
      expect(patterns).to include('Authorization')
      expect(patterns).to include('Conditional logic')
    end
  end
end
