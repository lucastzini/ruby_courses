require_relative '../exercises'

describe 'Form Helpers Exercises' do
  describe 'Exercise 1: Basic Form Helpers' do
    it 'has form_with helper' do
      forms = FormHelpersExercise1.form_basic_helpers
      expect(forms).to include('form_with')
      expect(forms).to include('f.label')
      expect(forms).to include('f.text_field')
    end

    it 'has text area' do
      forms = FormHelpersExercise1.form_basic_helpers
      expect(forms).to include('f.text_area')
    end

    it 'has select field' do
      forms = FormHelpersExercise1.form_basic_helpers
      expect(forms).to include('f.select')
    end

    it 'has submit button' do
      forms = FormHelpersExercise1.form_basic_helpers
      expect(forms).to include('f.submit')
    end

    it 'has input field helpers' do
      inputs = FormHelpersExercise1.form_input_helpers
      expect(inputs).to include('f.email_field')
      expect(inputs).to include('f.password_field')
      expect(inputs).to include('f.file_field')
    end
  end

  describe 'Exercise 2: Select & Collection Helpers' do
    it 'has select dropdown' do
      selects = FormHelpersExercise2.select_helpers
      expect(selects).to include('f.select')
    end

    it 'has radio buttons' do
      selects = FormHelpersExercise2.select_helpers
      expect(selects).to include('f.radio_button')
      expect(selects).to include('f.label')
    end

    it 'has checkboxes' do
      selects = FormHelpersExercise2.select_helpers
      expect(selects).to include('f.check_box')
    end

    it 'has collection_select' do
      collection = FormHelpersExercise2.collection_helpers
      expect(collection).to include('collection_select')
      expect(collection).to include('collection_checkboxes')
    end
  end

  describe 'Exercise 3: Labels & Hints' do
    it 'has label helpers' do
      labels = FormHelpersExercise3.form_labels_and_hints
      expect(labels).to include('f.label')
    end

    it 'has placeholder' do
      labels = FormHelpersExercise3.form_labels_and_hints
      expect(labels).to include('placeholder:')
    end

    it 'has help text' do
      labels = FormHelpersExercise3.form_labels_and_hints
      expect(labels).to include('help-text')
    end

    it 'has error display' do
      labels = FormHelpersExercise3.form_labels_and_hints
      expect(labels).to include('error-message')
    end
  end

  describe 'Exercise 4: Buttons & Custom Builders' do
    it 'has submit buttons' do
      buttons = FormHelpersExercise4.form_buttons_and_submit
      expect(buttons).to include('f.submit')
      expect(buttons).to include('data: { disable_with:')
    end

    it 'has custom form builder' do
      builder = FormHelpersExercise4.form_builder_custom
      expect(builder).to include('ActionView::Helpers::FormBuilder')
      expect(builder).to include('text_field_with_label')
    end
  end
end
