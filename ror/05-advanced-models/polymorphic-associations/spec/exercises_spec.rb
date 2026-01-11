require_relative '../exercises'

describe 'Polymorphic Associations Exercises' do
  describe 'Exercise 1: Polymorphic Basics' do
    it 'has polymorphic setup' do
      basic = PolymorphicExercise1.polymorphic_basics
      expect(basic).to include('references :commentable, polymorphic: true')
      expect(basic).to include('as: :commentable')
    end

    it 'has polymorphic belongs_to' do
      basic = PolymorphicExercise1.polymorphic_basics
      expect(basic).to include('belongs_to :commentable, polymorphic: true')
    end

    it 'has naming conventions' do
      naming = PolymorphicExercise1.polymorphic_naming_conventions
      expect(naming).to include('commentable_type')
      expect(naming).to include('commentable_id')
    end
  end

  describe 'Exercise 2: Scopes & Queries' do
    it 'has polymorphic filtering' do
      scopes = PolymorphicExercise2.polymorphic_scopes_and_queries
      expect(scopes).to include("where(commentable_type: 'Post')")
    end

    it 'has polymorphic STI' do
      sti = PolymorphicExercise2.polymorphic_with_stl
      expect(sti).to include('ImageAttachment < Attachment')
      expect(sti).to include('polymorphic: true')
    end
  end

  describe 'Exercise 3: Forms & Controllers' do
    it 'has polymorphic form' do
      form = PolymorphicExercise3.polymorphic_form
      expect(form).to include('[@commentable, @comment]')
      expect(form).to include('polymorphic_path')
    end

    it 'has polymorphic controller' do
      controller = PolymorphicExercise3.polymorphic_controller
      expect(controller).to include('set_commentable')
      expect(controller).to include('params[:post_id]')
      expect(controller).to include('params[:article_id]')
    end
  end
end
