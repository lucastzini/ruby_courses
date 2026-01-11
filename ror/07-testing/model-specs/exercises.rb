# Testing - Model Specs - Exercises
# Master testing Rails models with RSpec

class ModelSpecExercise1
  def self.model_validations_spec
    <<~RUBY
      require 'rails_helper'

      describe Post do
        subject { build(:post) }

        # Using shoulda-matchers (optional but recommended)
        # gem 'shoulda-matchers'

        describe "validations" do
          it { is_expected.to validate_presence_of(:title) }
          it { is_expected.to validate_presence_of(:body) }
          it { is_expected.to validate_length_of(:title).is_at_least(3) }
          it { is_expected.to validate_length_of(:body).is_at_least(10) }
          it { is_expected.to validate_uniqueness_of(:slug) }
        end

        # Without shoulda
        describe "validations" do
          it "requires title" do
            post = build(:post, title: nil)
            expect(post).not_to be_valid
            expect(post.errors[:title]).to include("can't be blank")
          end

          it "requires minimum title length" do
            post = build(:post, title: "ab")
            expect(post).not_to be_valid
          end
        end
      end
    RUBY
  end

  def self.model_associations_spec
    <<~RUBY
      require 'rails_helper'

      describe Post do
        it { is_expected.to belong_to(:user) }
        it { is_expected.to have_many(:comments) }
        it { is_expected.to have_many(:tags).through(:taggings) }

        describe "association behavior" do
          let(:user) { create(:user) }
          let(:post) { create(:post, user: user) }

          it "destroys comments when post deleted" do
            comment = create(:comment, post: post)
            expect { post.destroy }.to change { Comment.count }.by(-1)
          end

          it "returns user's posts" do
            post2 = create(:post, user: user)
            expect(user.posts).to include(post, post2)
          end
        end
      end
    RUBY
  end
end

class ModelSpecExercise2
  def self.model_scopes_spec
    <<~RUBY
      require 'rails_helper'

      describe Post do
        describe "scopes" do
          let!(:published_post) { create(:post, published: true) }
          let!(:draft_post) { create(:post, published: false) }

          describe ".published" do
            it "returns only published posts" do
              expect(Post.published).to include(published_post)
              expect(Post.published).not_to include(draft_post)
            end
          end

          describe ".by_user" do
            let(:user) { create(:user) }
            let!(:user_post) { create(:post, user: user) }
            let!(:other_post) { create(:post) }

            it "returns posts by given user" do
              expect(Post.by_user(user.id)).to include(user_post)
              expect(Post.by_user(user.id)).not_to include(other_post)
            end
          end

          describe "chainable scopes" do
            it "combines scopes" do
              user = create(:user)
              user_published = create(:post, user: user, published: true)
              user_draft = create(:post, user: user, published: false)

              result = Post.by_user(user.id).published
              expect(result).to include(user_published)
              expect(result).not_to include(user_draft)
            end
          end
        end
      end
    RUBY
  end

  def self.model_callbacks_spec
    <<~RUBY
      require 'rails_helper'

      describe Post do
        describe "callbacks" do
          describe "before_save" do
            it "generates slug from title" do
              post = build(:post, title: "Hello World", slug: nil)
              post.save
              expect(post.slug).to eq("hello-world")
            end
          end

          describe "after_create" do
            it "sends notification email" do
              expect(PostMailer).to receive(:creation_email).and_call_original
              create(:post)
            end

            it "increments user's post count" do
              user = create(:user)
              expect {
                create(:post, user: user)
              }.to change { user.posts_count }.by(1)
            end
          end

          describe "before_destroy" do
            it "archives post before deletion" do
              post = create(:post)
              expect {
                post.destroy
              }.to change { Archive.count }.by(1)
            end
          end
        end
      end
    RUBY
  end
end

class ModelSpecExercise3
  def self.model_custom_methods_spec
    <<~RUBY
      require 'rails_helper'

      describe Post do
        let(:post) { build(:post) }

        describe "#published?" do
          it "returns true if published_at is in past" do
            post.published_at = 1.day.ago
            expect(post).to be_published
          end

          it "returns false if published_at is nil" do
            post.published_at = nil
            expect(post).not_to be_published
          end

          it "returns false if published_at is in future" do
            post.published_at = 1.day.from_now
            expect(post).not_to be_published
          end
        end

        describe "#excerpt" do
          it "returns first 100 characters" do
            post.body = "a" * 150
            expect(post.excerpt.length).to eq(100)
          end

          it "handles short body" do
            post.body = "short"
            expect(post.excerpt).to eq("short")
          end
        end

        describe "#word_count" do
          it "counts words correctly" do
            post.body = "one two three four five"
            expect(post.word_count).to eq(5)
          end
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_model_validations
  puts ModelSpecExercise1.model_validations_spec
end

def solution_model_scopes
  puts ModelSpecExercise2.model_scopes_spec
end

if __FILE__ == $0
  puts "===== MODEL SPECS EXERCISES ====="
  solution_model_validations
end
