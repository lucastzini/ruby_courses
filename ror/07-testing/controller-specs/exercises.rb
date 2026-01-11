# Testing - Controller Specs - Exercises
# Master testing Rails controllers with RSpec

class ControllerSpecExercise1
  def self.controller_spec_basics
    <<~RUBY
      require 'rails_helper'

      describe PostsController do
        let(:post) { create(:post) }
        let(:user) { create(:user) }

        before { sign_in user }

        describe "GET #index" do
          it "returns http success" do
            get :index
            expect(response).to have_http_status(:success)
          end

          it "assigns all posts" do
            post1 = create(:post)
            post2 = create(:post)
            get :index
            expect(assigns(:posts)).to match_array([post1, post2])
          end

          it "renders index template" do
            get :index
            expect(response).to render_template(:index)
          end
        end

        describe "GET #show" do
          it "returns http success" do
            get :show, params: { id: post.id }
            expect(response).to have_http_status(:success)
          end

          it "assigns the post" do
            get :show, params: { id: post.id }
            expect(assigns(:post)).to eq(post)
          end
        end
      end
    RUBY
  end

  def self.controller_post_spec
    <<~RUBY
      describe PostsController do
        let(:user) { create(:user) }
        let(:valid_attributes) { attributes_for(:post) }
        let(:invalid_attributes) { attributes_for(:post, title: nil) }

        before { sign_in user }

        describe "POST #create" do
          context "with valid parameters" do
            it "creates a new post" do
              expect {
                post :create, params: { post: valid_attributes }
              }.to change(Post, :count).by(1)
            end

            it "redirects to the post" do
              post :create, params: { post: valid_attributes }
              expect(response).to redirect_to(Post.last)
            end
          end

          context "with invalid parameters" do
            it "does not create post" do
              expect {
                post :create, params: { post: invalid_attributes }
              }.not_to change(Post, :count)
            end

            it "renders new template" do
              post :create, params: { post: invalid_attributes }
              expect(response).to render_template(:new)
            end
          end
        end

        describe "PATCH #update" do
          it "updates the post" do
            patch :update, params: {
              id: post.id,
              post: { title: "Updated" }
            }
            expect(post.reload.title).to eq("Updated")
          end

          it "redirects to post" do
            patch :update, params: {
              id: post.id,
              post: { title: "Updated" }
            }
            expect(response).to redirect_to(post)
          end
        end

        describe "DELETE #destroy" do
          it "deletes the post" do
            post_to_delete = create(:post)
            expect {
              delete :destroy, params: { id: post_to_delete.id }
            }.to change(Post, :count).by(-1)
          end

          it "redirects to posts" do
            delete :destroy, params: { id: post.id }
            expect(response).to redirect_to(posts_url)
          end
        end
      end
    RUBY
  end
end

class ControllerSpecExercise2
  def self.controller_filters_spec
    <<~RUBY
      describe PostsController do
        describe "filters" do
          describe "before_action :set_post" do
            it "sets @post for show" do
              post = create(:post)
              get :show, params: { id: post.id }
              expect(assigns(:post)).to eq(post)
            end
          end

          describe "before_action :authorize_user!" do
            let(:post) { create(:post) }
            let(:other_user) { create(:user) }

            it "allows post owner to edit" do
              sign_in post.user
              get :edit, params: { id: post.id }
              expect(response).to have_http_status(:success)
            end

            it "denies non-owner from editing" do
              sign_in other_user
              get :edit, params: { id: post.id }
              expect(response).to redirect_to(posts_url)
            end
          end

          describe "before_action :authenticate_user!" do
            it "redirects unauthenticated user" do
              get :new
              expect(response).to redirect_to(new_user_session_path)
            end
          end
        end
      end
    RUBY
  end

  def self.controller_rendering_spec
    <<~RUBY
      describe PostsController do
        let(:post) { create(:post) }

        describe "rendering" do
          it "renders JSON for API request" do
            get :show, params: { id: post.id }, format: :json
            expect(response.content_type).to include("application/json")
          end

          it "passes data to view" do
            get :show, params: { id: post.id }
            expect(assigns(:post)).to eq(post)
          end

          it "sets flash message" do
            post :create, params: { post: attributes_for(:post) }
            expect(flash[:notice]).to be_present
          end
        end
      end
    RUBY
  end
end

class ControllerSpecExercise3
  def self.request_specs
    <<~RUBY
      # Request specs (integration-like, prefer controller specs)
      require 'rails_helper'

      describe "Posts API" do
        describe "GET /api/v1/posts" do
          it "returns posts" do
            post1 = create(:post)
            post2 = create(:post)

            get "/api/v1/posts"

            expect(response).to have_http_status(:success)
            json = JSON.parse(response.body)
            expect(json.length).to eq(2)
          end
        end

        describe "POST /api/v1/posts" do
          it "creates post" do
            expect {
              post "/api/v1/posts", params: {
                post: attributes_for(:post)
              }
            }.to change(Post, :count).by(1)
          end

          it "returns 201 status" do
            post "/api/v1/posts", params: {
              post: attributes_for(:post)
            }
            expect(response).to have_http_status(:created)
          end
        end
      end
    RUBY
  end
end

# Solution Functions
def solution_controller_basics
  puts ControllerSpecExercise1.controller_spec_basics
end

def solution_controller_post
  puts ControllerSpecExercise1.controller_post_spec
end

if __FILE__ == $0
  puts "===== CONTROLLER SPECS EXERCISES ====="
  solution_controller_basics
end
