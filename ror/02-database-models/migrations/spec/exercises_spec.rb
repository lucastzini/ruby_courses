require_relative '../exercises'

describe 'Migrations Exercises' do
  describe 'Exercise 1: Generate Migrations' do
    it 'has migration generation commands' do
      commands = MigrationsExercise1.generate_migration
      expect(commands).to include('rails generate migration CreateUsers')
      expect(commands).to include('rails db:migrate')
      expect(commands).to include('rails db:rollback')
    end

    it 'has create table migration' do
      migration = MigrationsExercise1.create_table_migration
      expect(migration).to include('create_table :users')
      expect(migration).to include('t.string')
      expect(migration).to include('t.timestamps')
      expect(migration).to include('add_index')
    end

    it 'lists column types' do
      types = MigrationsExercise1.column_types
      expect(types).to include('string')
      expect(types).to include('text')
      expect(types).to include('integer')
      expect(types).to include('datetime')
      expect(types).to include('references')
    end
  end

  describe 'Exercise 2: Modify Tables' do
    it 'has add column migration' do
      migration = MigrationsExercise2.add_column_migration
      expect(migration).to include('add_column :users, :phone')
      expect(migration).to include('default: false')
    end

    it 'has remove column migration' do
      migration = MigrationsExercise2.remove_column_migration
      expect(migration).to include('remove_column :users, :password')
    end

    it 'has rename column migration' do
      migration = MigrationsExercise2.rename_column_migration
      expect(migration).to include('rename_column')
      expect(migration).to include(':phone')
      expect(migration).to include(':phone_number')
    end

    it 'has modify column migration' do
      migration = MigrationsExercise2.modify_column_migration
      expect(migration).to include('change_column')
      expect(migration).to include('change_column_null')
      expect(migration).to include('change_column_default')
    end
  end

  describe 'Exercise 3: Foreign Keys' do
    it 'has foreign key constraints' do
      fk = MigrationsExercise3.foreign_keys
      expect(fk).to include('references :user')
      expect(fk).to include('foreign_key: true')
    end

    it 'has cascading deletes' do
      cascading = MigrationsExercise3.cascading_deletes
      expect(cascading).to include('on_delete: :cascade')
      expect(cascading).to include('on_delete: :nullify')
    end
  end

  describe 'Exercise 4: Indexes' do
    it 'has single column indexes' do
      indexes = MigrationsExercise4.indexes
      expect(indexes).to include('add_index :posts, :user_id')
      expect(indexes).to include('unique: true')
    end

    it 'has composite indexes' do
      indexes = MigrationsExercise4.indexes
      expect(indexes).to include('[:user_id, :created_at]')
      expect(indexes).to include('[:status, :published_at]')
    end

    it 'has remove index migration' do
      migration = MigrationsExercise4.remove_index
      expect(migration).to include('remove_index')
    end
  end

  describe 'Exercise 5: Data Migrations' do
    it 'has data migration with up/down' do
      migration = MigrationsExercise5.data_migration
      expect(migration).to include('def up')
      expect(migration).to include('def down')
      expect(migration).to include('Post.find_each')
      expect(migration).to include('update_column')
    end

    it 'has reversible migration' do
      migration = MigrationsExercise5.reversible_migration
      expect(migration).to include('reversible')
      expect(migration).to include('dir.up')
      expect(migration).to include('dir.down')
    end
  end

  describe 'Exercise 6: Schema Management' do
    it 'has schema dumping commands' do
      commands = MigrationsExercise6.schema_dumping
      expect(commands).to include('rails db:schema:dump')
      expect(commands).to include('rails db:schema:load')
      expect(commands.join).to include('db/schema.rb')
    end

    it 'lists migration best practices' do
      practices = MigrationsExercise6.migration_best_practices
      expect(practices.length).to be >= 8
      expect(practices.join).to include('reversible')
      expect(practices.join).to include('update_column')
      expect(practices.join).to include('validations')
    end
  end
end
