# Advanced Models - Single Table Inheritance - Exercises
# Share behavior across different types using one table

class STIExercise1
  def self.sti_basic_setup
    <<~RUBY
      # Single table with type column
      class CreateVehicles < ActiveRecord::Migration[6.0]
        def change
          create_table :vehicles do |t|
            t.string :type, null: false         # STI type column
            t.string :make
            t.string :model
            t.string :color
            t.integer :wheels, default: 4
            t.integer :doors
            t.boolean :has_trunk
            t.timestamps
          end
          add_index :vehicles, :type
        end
      end

      # Base class
      class Vehicle < ApplicationRecord
        validates :make, :model, :color, presence: true

        def vehicle_type
          self.class.name.downcase
        end
      end

      # Subclasses (STI)
      class Car < Vehicle
        validates :doors, presence: true
        validates :doors, inclusion: { in: 2..5 }

        def trunk?
          has_trunk?
        end
      end

      class Truck < Vehicle
        validates :bed_length, presence: true

        def can_carry_cargo?
          true
        end
      end

      class Motorcycle < Vehicle
        validates :wheels, inclusion: { in: 2 }

        def wheelie?
          true
        end
      end

      # Usage
      car = Car.create(make: "Toyota", model: "Camry", color: "blue", doors: 4, has_trunk: true)
      truck = Truck.create(make: "Ford", model: "F-150", color: "red")
      motorcycle = Motorcycle.create(make: "Harley", model: "Street 750", color: "black")

      # Queries
      Vehicle.all              # All vehicles
      Car.all                  # Only cars
      Truck.all                # Only trucks
      Vehicle.where(make: "Toyota")  # All Toyota vehicles

      # Type checking
      car.is_a?(Car)           # true
      car.is_a?(Vehicle)       # true
      car.class.name           # "Car"
      car.type                 # "Car"
    RUBY
  end

  def self.sti_callbacks_and_scopes
    <<~RUBY
      class Vehicle < ApplicationRecord
        scope :by_type, ->(type) { where(type: type) }
        scope :available, -> { where(available: true) }

        before_create :set_default_status
        after_create :log_creation

        private

        def set_default_status
          self.available = true
        end

        def log_creation
          Rails.logger.info "Created #{self.class.name}: #{make} #{model}"
        end
      end

      class Car < Vehicle
        before_save :validate_legal_doors
        after_save :update_trunk_insurance

        private

        def validate_legal_doors
          errors.add(:doors, "invalid") if doors < 2 || doors > 5
        end

        def update_trunk_insurance
          # Adjust insurance based on trunk
        end
      end
    RUBY
  end
end

class STIExercise2
  def self.sti_polymorphic_vs_sti
    <<~RUBY
      # STI - Single Table
      # Best for: Related types with shared structure & behavior
      # Pros: Simple queries, single table
      # Cons: Sparse columns if types differ widely

      class Vehicle < ApplicationRecord
        # All vehicles share this table
        # Car might not use bed_length
        # Truck might not use has_trunk
      end

      class Car < Vehicle
      end

      class Truck < Vehicle
      end

      # Polymorphic - Multiple Tables
      # Best for: Unrelated types with different structures
      # Pros: Clean, focused tables
      # Cons: More complex queries

      class Bike < ApplicationRecord
        has_many :gears
      end

      class Car < ApplicationRecord
        has_many :doors
      end

      class Comment < ApplicationRecord
        belongs_to :commentable, polymorphic: true
      end

      # When to use what:
      # - Inheritance hierarchy -> STI (Car IS-A Vehicle)
      # - Composition -> Polymorphic (Comment IS-ON many types)
    RUBY
  end

  def self.sti_with_associations
    <<~RUBY
      class Fleet < ApplicationRecord
        has_many :vehicles, dependent: :destroy
        has_many :cars, -> { where(type: 'Car') }, class_name: 'Car'
        has_many :trucks, -> { where(type: 'Truck') }, class_name: 'Truck'
      end

      class Vehicle < ApplicationRecord
        belongs_to :fleet

        # Can use polymorphic association
        has_many :insurance_claims, as: :insurable
      end

      class Car < Vehicle
      end

      class Truck < Vehicle
      end

      # Usage
      fleet = Fleet.first
      fleet.vehicles      # All vehicles
      fleet.cars          # Only cars
      fleet.trucks        # Only trucks
      fleet.cars.create(make: "Toyota", model: "Camry")
    RUBY
  end
end

class STIExercise3
  def self.sti_best_practices
    <<~RUBY
      # Best practices for STI

      class Vehicle < ApplicationRecord
        validates :make, :model, presence: true

        # Don't override initialize
        # Don't use mass assignment for type
        attr_readonly :type

        # Use scopes instead of filtering
        scope :motorcycles, -> { where(type: 'Motorcycle') }
        scope :trucks, -> { where(type: 'Truck') }

        # Use concerns for shared behavior
      end

      # Problems to avoid:
      # 1. Too many empty methods in subclasses
      #    -> Rethink your hierarchy
      # 2. Subclass-specific columns that are usually NULL
      #    -> Maybe use polymorphic instead
      # 3. Complex conditional logic based on type
      #    -> Move to subclass methods
      # 4. Forgetting attr_readonly :type
      #    -> Prevent type change after creation

      class Car < Vehicle
        # Good: specific behavior
        def open_trunk
          if has_trunk?
            # open trunk
          end
        end

        # Bad: checking type repeatedly
        # if self.type == 'Car'
        #   do something
        # end
      end
    RUBY
  end
end

# Solution Functions
def solution_sti_basic
  puts STIExercise1.sti_basic_setup
end

def solution_sti_associations
  puts STIExercise2.sti_with_associations
end

if __FILE__ == $0
  puts "===== STI EXERCISES ====="
  solution_sti_basic
end
