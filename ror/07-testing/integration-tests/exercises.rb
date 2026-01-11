# Testing - Integration Tests - Exercises
# Master end-to-end testing with Capybara

class IntegrationTestExercise1
  def self.capybara_setup
    <<~RUBY
      # Gemfile
      group :test do
        gem 'capybara'
        gem 'selenium-webdriver'  # For JavaScript testing
      end

      # spec/spec_helper.rb
      RSpec.configure do |config|
        config.use_transactional_fixtures = false
      end

      # spec/support/capybara.rb
      Capybara.default_driver = :rack_test
      Capybara.javascript_driver = :selenium_chrome

      # Basic integration spec structure
      # spec/features/user_creates_post_spec.rb
      require 'rails_helper'

      feature "User creates a post" do
        scenario "with valid attributes" do
          user = create(:user)
          login_as user

          visit new_post_path
          fill_in "Title", with: "My Post"
          fill_in "Body", with: "Post content here"
          click_button "Create Post"

          expect(page).to have_content("Post created successfully")
          expect(page).to have_content("My Post")
        end

        scenario "with invalid attributes" do
          user = create(:user)
          login_as user

          visit new_post_path
          click_button "Create Post"

          expect(page).to have_content("can't be blank")
        end
      end
    RUBY
  end

  def self.capybara_interactions
    <<~RUBY
      # Visit pages
      visit posts_path
      visit post_path(post)

      # Fill forms
      fill_in "Title", with: "My Title"
      fill_in "Body", with: "Content"
      fill_in "post[title]", with: "Title"  # By attribute

      # Select/Check
      select "Draft", from: "Status"
      check "Published"
      uncheck "Featured"

      # Click
      click_button "Create Post"
      click_link "Edit"
      click_on "Save"

      # Assertions
      expect(page).to have_content("Success")
      expect(page).not_to have_content("Error")
      expect(page).to have_selector("h1", text: "Posts")
      expect(page).to have_css(".alert")
      expect(page).to have_field("Title")
      expect(page).to have_button("Save")

      # Current page
      expect(current_path).to eq(post_path(post))
      expect(current_url).to include("/posts")

      # Wait for elements
      expect(page).to have_content("Loading...", wait: 10)

      # Find elements
      button = find_button("Save")
      field = find_field("Title")
      element = find(".alert")
    RUBY
  end
end

class IntegrationTestExercise2
  def self.integration_user_flow
    <<~RUBY
      require 'rails_helper'

      feature "User workflow" do
        scenario "User signs up and creates post" do
          # Sign up
          visit new_user_registration_path
          fill_in "Email", with: "user@example.com"
          fill_in "Password", with: "password123"
          fill_in "Password confirmation", with: "password123"
          click_button "Sign up"

          expect(page).to have_content("Welcome")

          # Create post
          click_link "New Post"
          fill_in "Title", with: "My First Post"
          fill_in "Body", with: "This is my first post content"
          click_button "Create Post"

          expect(page).to have_content("Post created successfully")
          expect(page).to have_content("My First Post")

          # Edit post
          click_link "Edit"
          fill_in "Title", with: "Updated Title"
          click_button "Update Post"

          expect(page).to have_content("Post updated successfully")
          expect(page).to have_content("Updated Title")

          # Delete post
          click_link "Delete"
          expect(page).to have_content("Post deleted")
          expect(page).not_to have_content("Updated Title")
        end
      end
    RUBY
  end

  def self.javascript_integration_test
    <<~RUBY
      require 'rails_helper'

      feature "Live post editing", js: true do
        scenario "edits post without page refresh" do
          post = create(:post)
          user = create(:user)
          login_as user

          visit post_path(post)
          click_button "Edit"

          fill_in "Title", with: "New Title"
          click_button "Save"

          # Wait for AJAX response
          expect(page).to have_content("Post updated")
          expect(page).to have_content("New Title")
          expect(current_path).to eq(post_path(post))
        end
      end
    RUBY
  end
end

class IntegrationTestExercise3
  def self.integration_test_best_practices
    <<~RUBY
      # Best practices for integration tests

      # 1. Use page objects for complex interactions
      class PostPage
        def initialize(driver = page)
          @driver = driver
        end

        def create_post(title, body)
          @driver.fill_in "Title", with: title
          @driver.fill_in "Body", with: body
          @driver.click_button "Create Post"
        end

        def edit_title(new_title)
          @driver.fill_in "Title", with: new_title
          @driver.click_button "Save"
        end

        def success_message
          @driver.find(".alert-success")
        end
      end

      # Usage
      feature "Create post" do
        scenario "with page object" do
          page_obj = PostPage.new
          page_obj.create_post("Title", "Body")
          expect(page_obj.success_message).to have_content("Created")
        end
      end

      # 2. Use before hooks for common setup
      before do
        @user = create(:user)
        login_as @user
      end

      # 3. Be specific with selectors
      expect(page).to have_selector("h1.page-title", text: "Posts")
      expect(page).to have_css(".btn-primary")

      # 4. Avoid sleeping - use wait
      # WRONG:
      sleep 2
      expect(page).to have_content("Loaded")

      # RIGHT:
      expect(page).to have_content("Loaded", wait: 10)

      # 5. Test user behavior, not implementation
    RUBY
  end
end

# Solution Functions
def solution_capybara_setup
  puts IntegrationTestExercise1.capybara_setup
end

def solution_user_flow
  puts IntegrationTestExercise2.integration_user_flow
end

if __FILE__ == $0
  puts "===== INTEGRATION TESTS EXERCISES ====="
  solution_capybara_setup
end
