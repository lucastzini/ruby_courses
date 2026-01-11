require_relative '../exercises'

describe 'Strong Parameters Exercises' do
  describe 'Exercise 1: Basic Permit' do
    it 'has require' do
      basic = StrongParametersExercise1.basic_permit
      expect(basic).to include('params.require(:post)')
    end

    it 'has permit' do
      basic = StrongParametersExercise1.basic_permit
      expect(basic).to include('.permit(:title, :body')
    end

    it 'has warning about permit!' do
      warning = StrongParametersExercise1.permit_all_warning
      expect(warning).to include('permit!')
      expect(warning).to include('DANGEROUS')
    end
  end

  describe 'Exercise 2: Nested & Array Parameters' do
    it 'has nested attributes' do
      nested = StrongParametersExercise2.nested_attributes
      expect(nested).to include('accepts_nested_attributes_for')
      expect(nested).to include('comments_attributes')
      expect(nested).to include('allow_destroy')
    end

    it 'has array parameters' do
      array = StrongParametersExercise2.array_parameters
      expect(array).to include('tag_ids: []')
    end
  end

  describe 'Exercise 3: Conditional Permit' do
    it 'has conditional permit' do
      conditional = StrongParametersExercise3.conditional_permit
      expect(conditional).to include('if current_user.admin?')
      expect(conditional).to include('permitted += [')
    end

    it 'has dynamic permit' do
      dynamic = StrongParametersExercise3.dynamic_permit
      expect(dynamic).to include('if params[:product][:type]')
      expect(dynamic).to include('permit(*')
    end
  end

  describe 'Exercise 4: API & Validation' do
    it 'has JSON API params' do
      json = StrongParametersExercise4.json_api_params
      expect(json).to include('Api::PostsController')
      expect(json).to include('render json:')
    end

    it 'has validation approach' do
      validation = StrongParametersExercise4.validation_and_permit
      expect(validation).to include('@post.comments.build')
      expect(validation).to include('comment_params')
    end
  end
end
