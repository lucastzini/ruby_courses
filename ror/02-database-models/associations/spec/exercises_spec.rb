require_relative '../exercises'

describe 'Associations Exercises' do
  describe 'Exercise 1: One-to-Many' do
    it 'has User with has_many posts' do
      model = AssociationsExercise1.one_to_many
      expect(model).to include('has_many :posts')
      expect(model).to include('dependent: :destroy')
    end

    it 'has Post with belongs_to user' do
      model = AssociationsExercise1.one_to_many
      expect(model).to include('belongs_to :user')
      expect(model).to include('validates :user_id')
    end

    it 'has migration with foreign key' do
      migration = AssociationsExercise1.migration_example
      expect(migration).to include('references :user')
      expect(migration).to include('foreign_key: true')
    end
  end

  describe 'Exercise 2: Many-to-Many' do
    it 'has Post with has_many tags through PostTag' do
      model = AssociationsExercise2.many_to_many
      expect(model).to include('has_many :post_tags')
      expect(model).to include('has_many :tags, through: :post_tags')
    end

    it 'has join table PostTag' do
      model = AssociationsExercise2.many_to_many
      expect(model).to include('class PostTag')
      expect(model).to include('belongs_to :post')
      expect(model).to include('belongs_to :tag')
    end

    it 'has join table migration' do
      migration = AssociationsExercise2.migration_join_table
      expect(migration).to include('references :post')
      expect(migration).to include('references :tag')
    end
  end

  describe 'Exercise 3: One-to-One' do
    it 'has User with has_one profile' do
      model = AssociationsExercise3.one_to_one
      expect(model).to include('has_one :profile')
      expect(model).to include('dependent: :destroy')
    end

    it 'has Profile with belongs_to user' do
      model = AssociationsExercise3.one_to_one
      expect(model).to include('class Profile')
      expect(model).to include('belongs_to :user')
    end

    it 'has unique index on user_id' do
      migration = AssociationsExercise3.one_to_one_migration
      expect(migration).to include('add_index :profiles, :user_id, unique: true')
    end
  end

  describe 'Exercise 4: Polymorphic Association' do
    it 'has Comment with polymorphic belongs_to' do
      model = AssociationsExercise4.polymorphic_association
      expect(model).to include('belongs_to :commentable, polymorphic: true')
    end

    it 'has Post and Article with has_many comments as' do
      model = AssociationsExercise4.polymorphic_association
      expect(model).to include('has_many :comments, as: :commentable')
    end

    it 'has polymorphic migration' do
      migration = AssociationsExercise4.polymorphic_migration
      expect(migration).to include('polymorphic: true')
      expect(migration).to include('commentable_id')
      expect(migration).to include('commentable_type')
    end
  end

  describe 'Exercise 5: Self-Join' do
    it 'has Employee with self-referential association' do
      model = AssociationsExercise5.self_join
      expect(model).to include('belongs_to :manager, class_name: \'Employee\'')
      expect(model).to include('has_many :subordinates')
    end

    it 'has migration with foreign key to same table' do
      migration = AssociationsExercise5.self_join_migration
      expect(migration).to include('references :manager')
      expect(migration).to include('to_table: :employees')
    end
  end

  describe 'Exercise 6: Association Callbacks' do
    it 'has dependent destroy' do
      callbacks = AssociationsExercise6.association_callbacks
      expect(callbacks).to include('dependent: :destroy')
    end

    it 'has dependent nullify' do
      callbacks = AssociationsExercise6.association_callbacks
      expect(callbacks).to include('dependent: :nullify')
    end

    it 'has before and after callbacks' do
      callbacks = AssociationsExercise6.association_callbacks
      expect(callbacks).to include('before_destroy')
      expect(callbacks).to include('after_create')
    end

    it 'lists all dependent options' do
      options = AssociationsExercise6.cascading_deletes
      expect(options.length).to be >= 5
      expect(options.join).to include(':destroy')
      expect(options.join).to include(':nullify')
      expect(options.join).to include(':restrict_with_error')
    end
  end
end
