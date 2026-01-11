# Testing - RSpec Basics - Exercises
# Master RSpec testing framework for Rails

class RSpecExercise1
  def self.rspec_setup_and_structure
    <<~RUBY
      # Gemfile
      group :test do
        gem 'rspec-rails'
      end

      # Setup
      rails generate rspec:install

      # Creates:
      # spec/spec_helper.rb
      # spec/rails_helper.rb
      # .rspec config file

      # Basic spec structure
      # spec/models/post_spec.rb
      require 'rails_helper'

      describe Post do
        it "is valid with valid attributes" do
          post = Post.new(title: "Test", body: "Content")
          expect(post).to be_valid
        end

        it "is invalid without a title" do
          post = Post.new(body: "Content")
          expect(post).to be_invalid
        end
      end

      # Run tests
      # bundle exec rspec
      # bundle exec rspec spec/models/post_spec.rb
      # bundle exec rspec spec/models/post_spec.rb:5  # Line 5
    RUBY
  end

  def self.rspec_describe_context
    <<~RUBY
      describe Post do
        # Group related tests
        context "validations" do
          it "requires a title" do
            post = Post.new(body: "Content")
            expect(post).to be_invalid
          end

          it "requires body" do
            post = Post.new(title: "Title")
            expect(post).to be_invalid
          end
        end

        context "associations" do
          it "belongs to user" do
            expect(Post.new).to respond_to(:user)
          end

          it "has many comments" do
            expect(Post.new).to respond_to(:comments)
          end
        end

        context "#published?" do
          it "returns true if published_at is in past" do
            post = Post.new(published_at: 1.day.ago)
            expect(post).to be_published
          end

          it "returns false if published_at is nil" do
            post = Post.new
            expect(post).not_to be_published
          end
        end
      end
    RUBY
  end
end

class RSpecExercise2
  def self.rspec_matchers
    <<~RUBY
      # Equality
      expect(5).to eq(5)
      expect([1, 2]).to eq([1, 2])

      # Identity (same object)
      array = [1, 2]
      expect(array).to be(array)

      # Comparison
      expect(10).to be > 5
      expect(10).to be >= 10
      expect(5).to be < 10
      expect(5).to be <= 5

      # Truthiness
      expect(true).to be_truthy
      expect(false).to be_falsy
      expect(nil).to be_nil

      # Type checking
      expect("string").to be_a(String)
      expect(5).to be_an(Integer)
      expect([]).to be_an(Array)

      # String matching
      expect("hello world").to include("world")
      expect("hello world").to start_with("hello")
      expect("hello world").to end_with("world")
      expect("hello world").to match(/world/)

      # Array/Hash matching
      expect([1, 2, 3]).to include(2)
      expect({a: 1}).to have_key(:a)
      expect({a: 1}).to have_value(1)

      # Range
      expect(5).to be_between(1, 10)

      # Exceptions
      expect { 1 / 0 }.to raise_error(ZeroDivisionError)
      expect { [].first }.not_to raise_error

      # Yielding
      expect { |b| 5.times(&b) }.to yield_control.exactly(5).times
    RUBY
  end

  def self.rspec_subject_and_let
    <<~RUBY
      describe Post do
        # subject - explicit test subject
        subject(:post) { Post.new(title: "Test") }

        it "is valid" do
          expect(post).to be_valid
        end

        # Implicit subject
        describe Post do
          it { is_expected.to be_valid }
        end

        # let - lazy evaluated variable
        describe "#published?" do
          let(:post) { Post.create(title: "Test") }

          it "returns true when published" do
            post.update(published_at: 1.day.ago)
            expect(post.published?).to be true
          end
        end

        # let! - immediately evaluated (eager)
        let!(:user) { User.create(name: "John") }

        it "creates user" do
          expect(User.count).to eq(1)
        end

        # Shared variables
        let(:user) { User.create }
        let(:post) { Post.create(user: user) }
      end
    RUBY
  end
end

class RSpecExercise3
  def self.rspec_hooks_and_before_after
    <<~RUBY
      describe Post do
        before(:all) do
          # Runs once before all tests in block
          puts "Setting up test data"
        end

        before(:each) do
          # Runs before each test (default)
          @post = Post.new
        end

        after(:each) do
          # Runs after each test
          @post = nil
        end

        after(:all) do
          # Runs once after all tests
          puts "Cleaning up"
        end

        it "test 1" do
          expect(@post).to be_new_record
        end

        it "test 2" do
          expect(@post).to be_new_record
        end
      end

      # Around hook
      around(:each) do |example|
        ActiveRecord::Base.transaction do
          example.run
          raise "Rollback"  # Rollback changes
        end
      end
    RUBY
  end

  def self.rspec_shared_examples
    <<~RUBY
      # Define shared behavior
      shared_examples "a valid model" do
        it { is_expected.to validate_presence_of :name }
        it { is_expected.to be_valid }
      end

      describe User do
        it_behaves_like "a valid model"
      end

      describe Post do
        it_behaves_like "a valid model"
      end

      # With parameters
      shared_examples "a published post" do |status|
        it "has correct status" do
          expect(subject.status).to eq(status)
        end
      end

      describe Post do
        context "when published" do
          subject { Post.create(status: "published") }
          it_behaves_like "a published post", "published"
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_rspec_setup
  puts RSpecExercise1.rspec_setup_and_structure
end

def solution_rspec_matchers
  puts RSpecExercise2.rspec_matchers
end

if __FILE__ == $0
  puts "===== RSPEC BASICS EXERCISES ====="
  solution_rspec_setup
end
