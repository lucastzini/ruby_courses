require_relative '../exercises'

describe 'JavaScript Integration Exercises' do
  describe 'Exercise 1: Rails UJS & AJAX' do
    it 'has rails ujs basics' do
      ujs = JavascriptIntegrationExercise1.rails_ujs_basics
      expect(ujs).to include('rails/ujs')
      expect(ujs).to include('data-confirm')
      expect(ujs).to include('method: :delete')
      expect(ujs).to include('remote: true')
    end

    it 'has AJAX with JS ERB' do
      ajax = JavascriptIntegrationExercise1.ajax_with_js_erb
      expect(ajax).to include('.js.erb')
      expect(ajax).to include('insertAdjacentHTML')
      expect(ajax).to include('escape_javascript')
    end
  end

  describe 'Exercise 2: Event Handlers & Validation' do
    it 'has event handlers' do
      events = JavascriptIntegrationExercise2.rails_event_handlers
      expect(events).to include('ajax:success')
      expect(events).to include('ajax:error')
      expect(events).to include('ajax:beforeSend')
      expect(events).to include('@rails/ujs')
    end

    it 'has form validation' do
      validation = JavascriptIntegrationExercise2.form_validation
      expect(validation).to include('required:')
      expect(validation).to include('minlength:')
      expect(validation).to include('pattern:')
      expect(validation).to include('data-validate')
    end
  end
end
