require_relative '../exercises'

describe 'Stimulus.js Exercises' do
  describe 'Exercise 1: Stimulus Basics & Hotwire' do
    it 'has stimulus controller' do
      stimulus = StimulusJsExercise1.stimulus_controller_basics
      expect(stimulus).to include('Controller')
      expect(stimulus).to include('static targets')
      expect(stimulus).to include('data-controller')
      expect(stimulus).to include('data-action')
    end

    it 'has hotwire integration' do
      hotwire = StimulusJsExercise1.stimulus_with_hotwire
      expect(hotwire).to include('Turbo')
      expect(hotwire).to include('static values')
      expect(hotwire).to include('turbo-stream')
    end
  end

  describe 'Exercise 2: Lifecycle & Debugging' do
    it 'has lifecycle methods' do
      lifecycle = StimulusJsExercise2.stimulus_element_lifecycle
      expect(lifecycle).to include('initialize()')
      expect(lifecycle).to include('connect()')
      expect(lifecycle).to include('disconnect()')
      expect(lifecycle).to include('Changed()')
    end

    it 'has element targeting' do
      lifecycle = StimulusJsExercise2.stimulus_element_lifecycle
      expect(lifecycle).to include('static targets')
      expect(lifecycle).to include('static classes')
      expect(lifecycle).to include('static values')
      expect(lifecycle).to include('Target.value =')
    end
  end
end
