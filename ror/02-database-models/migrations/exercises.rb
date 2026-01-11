# Database Models - Migrations - Exercises
# Master database migrations and schema management

class MigrationsExercise1
  def self.generate_migration
    [
      'rails generate migration CreateUsers',
      'rails generate migration AddEmailToUsers',
      'rails generate migration RemovePasswordFromUsers',
      'rails db:migrate',
      'rails db:rollback'
    ]
  end

  def self.create_table_migration
    <<~RUBY
      class CreateUsers < ActiveRecord::Migration[6.0]
        def change
          create_table :users do |t|
            t.string :name, null: false
            t.string :email, null: false
            t.string :password_digest
            t.text :bio
            t.boolean :admin, default: false
            t.datetime :last_login_at
            t.references :company

            t.timestamps
          end

          add_index :users, :email, unique: true
          add_index :users, :name
        end
      end
    RUBY
  end

  def self.column_types
    {
      'string' => 'VARCHAR(255)',
      'text' => 'TEXT',
      'integer' => 'INTEGER',
      'bigint' => 'BIGINT',
      'float' => 'FLOAT',
      'decimal' => 'DECIMAL',
      'boolean' => 'BOOLEAN',
      'datetime' => 'DATETIME',
      'date' => 'DATE',
      'time' => 'TIME',
      'json' => 'JSON',
      'references' => 'Foreign key'
    }
  end
end

class MigrationsExercise2
  def self.add_column_migration
    <<~RUBY
      class AddPhoneToUsers < ActiveRecord::Migration[6.0]
        def change
          add_column :users, :phone, :string
          add_column :users, :verified, :boolean, default: false
        end
      end
    RUBY
  end

  def self.remove_column_migration
    <<~RUBY
      class RemovePasswordFromUsers < ActiveRecord::Migration[6.0]
        def change
          remove_column :users, :password
        end
      end
    RUBY
  end

  def self.rename_column_migration
    <<~RUBY
      class RenamePhoneToPhoneNumber < ActiveRecord::Migration[6.0]
        def change
          rename_column :users, :phone, :phone_number
        end
      end
    RUBY
  end

  def self.modify_column_migration
    <<~RUBY
      class ChangeEmailTypeInUsers < ActiveRecord::Migration[6.0]
        def change
          change_column :users, :email, :text
          change_column_null :users, :email, false
          change_column_default :users, :admin, false
        end
      end
    RUBY
  end
end

class MigrationsExercise3
  def self.foreign_keys
    <<~RUBY
      class CreatePosts < ActiveRecord::Migration[6.0]
        def change
          create_table :posts do |t|
            t.string :title
            t.text :content
            t.references :user, null: false, foreign_key: true
            t.references :blog, foreign_key: { to_table: :blogs }

            t.timestamps
          end
        end
      end

      # Usage:
      # t.references :user creates user_id column
      # foreign_key: true adds FK constraint
      # on_delete: :cascade deletes posts when user is deleted
      # on_delete: :nullify sets user_id to NULL
    RUBY
  end

  def self.cascading_deletes
    <<~RUBY
      class CreateComments < ActiveRecord::Migration[6.0]
        def change
          create_table :comments do |t|
            t.text :content
            t.references :post, null: false, 
                         foreign_key: { on_delete: :cascade }
            t.references :user, null: false, 
                         foreign_key: { on_delete: :nullify }

            t.timestamps
          end
        end
      end
    RUBY
  end
end

class MigrationsExercise4
  def self.indexes
    <<~RUBY
      class AddIndexesToPosts < ActiveRecord::Migration[6.0]
        def change
          # Single column index
          add_index :posts, :user_id
          add_index :posts, :slug, unique: true

          # Composite index
          add_index :posts, [:user_id, :created_at]
          add_index :posts, [:status, :published_at]

          # Expression index (PostgreSQL)
          add_index :posts, 'LOWER(title)', name: 'index_posts_on_lower_title'
        end
      end
    RUBY
  end

  def self.remove_index
    <<~RUBY
      class RemoveIndexesFromPosts < ActiveRecord::Migration[6.0]
        def change
          remove_index :posts, :user_id
          remove_index :posts, name: 'index_posts_on_lower_title'
        end
      end
    RUBY
  end
end

class MigrationsExercise5
  def self.data_migration
    <<~RUBY
      class PopulateSlugInPosts < ActiveRecord::Migration[6.0]
        def up
          Post.find_each do |post|
            post.update_column :slug, post.title.parameterize
          end
        end

        def down
          Post.update_all(slug: nil)
        end
      end

      # Usage:
      # rails db:migrate          # Runs up
      # rails db:rollback         # Runs down
      # update_column skips validations
    RUBY
  end

  def self.reversible_migration
    <<~RUBY
      class AddStatusToPosts < ActiveRecord::Migration[6.0]
        def up
          add_column :posts, :status, :string, default: 'draft'
        end

        def down
          remove_column :posts, :status
        end
      end

      # Or use reversible:
      class AddStatusToPosts < ActiveRecord::Migration[6.0]
        def change
          reversible do |dir|
            dir.up do
              add_column :posts, :status, :string, default: 'draft'
            end

            dir.down do
              remove_column :posts, :status
            end
          end
        end
      end
    RUBY
  end
end

class MigrationsExercise6
  def self.schema_dumping
    [
      'rails db:schema:dump',
      'rails db:schema:load',
      'db/schema.rb contains current schema',
      'Git should track schema.rb',
      'Never edit schema.rb directly'
    ]
  end

  def self.migration_best_practices
    [
      'One semantic change per migration',
      'Make migrations reversible (up/down)',
      'Use references for foreign keys',
      'Add indexes for foreign keys and unique constraints',
      'Test migrations with rake db:migrate:redo',
      'Use guard clauses to prevent re-running',
      'Use update_column to skip validations in data migrations',
      'Never use application code in migrations'
    ]
  end
end

# Solution Functions
def solution_create_table
  puts MigrationsExercise1.create_table_migration
end

def solution_add_column
  puts MigrationsExercise2.add_column_migration
end

def solution_foreign_keys
  puts MigrationsExercise3.foreign_keys
end

def solution_indexes
  puts MigrationsExercise4.indexes
end

if __FILE__ == $0
  puts "===== MIGRATIONS EXERCISES ====="
  solution_create_table
end
