# Testing - Test Coverage - Exercises
# Master measuring and improving test coverage

class TestCoverageExercise1
  def self.coverage_setup_with_simplecov
    <<~RUBY
      # Gemfile
      group :test do
        gem 'simplecov', require: false
      end

      # spec/spec_helper.rb (at the TOP, before other requires)
      require 'simplecov'
      SimpleCov.start 'rails' do
        add_filter 'version.rb'
        add_filter 'routes.rb'
        add_group 'Models', 'app/models'
        add_group 'Controllers', 'app/controllers'
        add_group 'Helpers', 'app/helpers'
      end

      # Run tests
      # bundle exec rspec
      # Open coverage/index.html in browser

      # Configuration options
      SimpleCov.start do
        # Minimum coverage percentage
        minimum_coverage 80

        # Fail on coverage drop
        minimum_coverage_by_file 70

        # Custom filters
        add_filter 'app/channels/'
        add_filter 'app/mailers/'
      end
    RUBY
  end

  def self.coverage_metrics
    <<~RUBY
      # Coverage metrics explained
      # Line Coverage: % of lines executed
      # Branch Coverage: % of if/else branches executed
      # Method Coverage: % of methods called

      class Post < ApplicationRecord
        def status
          if published?
            "Published"
          elsif draft?
            "Draft"
          else
            "Archived"
          end
        end
      end

      # Without full branch coverage:
      it "returns published when published" do
        post.published_at = 1.day.ago
        expect(post.status).to eq("Published")
      end

      # With full branch coverage:
      it "returns published" do
        post.published_at = 1.day.ago
        expect(post.status).to eq("Published")
      end

      it "returns draft" do
        post.status = "draft"
        expect(post.status).to eq("Draft")
      end

      it "returns archived" do
        post.status = "archived"
        expect(post.status).to eq("Archived")
      end
    RUBY
  end
end

class TestCoverageExercise2
  def self.coverage_targets_and_priorities
    <<~RUBY
      # Not all code needs 100% coverage
      # Prioritize coverage for:

      # 1. Models and business logic (95%+ critical)
      class User < ApplicationRecord
        def active?
          !archived? && email_confirmed?
        end
      end

      it "is active when confirmed and not archived" do
        user = build(:user, archived: false, email_confirmed: true)
        expect(user).to be_active
      end

      # 2. Controllers - main flows (80%+ for happy path)
      class PostsController < ApplicationController
        def create
          @post = Post.new(post_params)
          if @post.save
            redirect_to @post
          else
            render :new
          end
        end
      end

      # Happy path (most important)
      it "creates post on valid params"
      it "re-renders on invalid params"

      # 3. Views - low priority (50%+, mainly test logic)
      # Most coverage comes from integration tests

      # 4. Helpers - if complex (70%+)
      # Skip coverage for:
      # - Generated code (migrations, routes)
      # - Third-party code
      # - View templates
      # - Configuration files
    RUBY
  end

  def self.coverage_improvements
    <<~RUBY
      # Improving coverage

      # 1. Use spec/spec_helper.rb to track history
      coverage_stats = {
        "models": 92,
        "controllers": 78,
        "helpers": 65
      }

      # 2. Focus on critical paths first
      # Test happy path thoroughly
      # Add edge cases incrementally

      # 3. Use debugging to find untested code
      # - Mark coverage in CI/CD
      # - Generate reports per commit
      # - Track trends

      # 4. Coverage tools
      # SimpleCov - Ruby coverage
      # CodeClimate - CI integration
      # Codecov.io - Hosted coverage reports

      # Example CI workflow (CircleCI)
      # - Run tests
      # - Generate coverage report
      # - Upload to Codecov
      # - Comment on PR if coverage drops
    RUBY
  end
end

class TestCoverageExercise3
  def self.uncovered_code_patterns
    <<~RUBY
      # Common uncovered code patterns

      # 1. Happy path vs error handling
      def create
        @user = User.new(user_params)
        if @user.save  # Usually tested
          redirect_to @user  # Often tested
        else  # Less likely to be tested
          render :new
        end
      end

      # 2. Authorization checks
      def edit
        @post = Post.find(params[:id])
        authorize_user!  # Might not be tested
      end

      # 3. Callbacks and side effects
      class Post < ApplicationRecord
        after_create :send_email  # Hard to test
        before_destroy :archive   # Less obvious
      end

      # 4. Conditional logic
      def discount
        if user.premium?  # Tested
          0.2
        elsif user.veteran?  # Maybe tested
          0.15
        else  # Least likely tested
          0
        end
      end

      # 5. Rails magic
      validates :email, presence: true  # Uses framework
      has_many :posts, dependent: :destroy  # Cascade logic

      # Strategy: Test edge cases
      # - Each conditional branch
      # - Each error condition
      # - Each authorization check
      # - Each integration point
    RUBY
  end
end

# Solution Functions
def solution_simplecov
  puts TestCoverageExercise1.coverage_setup_with_simplecov
end

def solution_coverage_metrics
  puts TestCoverageExercise1.coverage_metrics
end

if __FILE__ == $0
  puts "===== TEST COVERAGE EXERCISES ====="
  solution_simplecov
end
