# Forms & Validation - Form Helpers - Exercises
# Master Rails form helpers for building HTML forms

class FormHelpersExercise1
  def self.form_basic_helpers
    <<~ERB
      <!-- Basic form -->
      <%= form_with(model: @post) do |f| %>
        <div class="field">
          <%= f.label :title %>
          <%= f.text_field :title %>
        </div>

        <div class="field">
          <%= f.label :body %>
          <%= f.text_area :body, rows: 10 %>
        </div>

        <div class="field">
          <%= f.label :published %>
          <%= f.check_box :published %>
        </div>

        <div class="field">
          <%= f.label :status %>
          <%= f.select :status, ['draft', 'published', 'archived'] %>
        </div>

        <div class="actions">
          <%= f.submit "Create Post" %>
        </div>
      <% end %>

      <!-- Simple form for creating without model -->
      <%= form_with local: true do |f| %>
        <%= f.text_field :search, placeholder: "Search..." %>
        <%= f.submit "Search" %>
      <% end %>
    ERB
  end

  def self.form_input_helpers
    <<~ERB
      <%= form_with(model: @post) do |f| %>
        <!-- Text inputs -->
        <%= f.text_field :title %>
        <%= f.text_area :body %>
        <%= f.email_field :email %>
        <%= f.password_field :password %>
        <%= f.url_field :website %>
        <%= f.number_field :rating %>
        <%= f.range_field :volume %>

        <!-- Date/Time inputs -->
        <%= f.datetime_select :published_at %>
        <%= f.date_field :release_date %>
        <%= f.time_field :start_time %>

        <!-- File upload -->
        <%= f.file_field :image %>

        <!-- Hidden field -->
        <%= f.hidden_field :user_id %>

        <!-- Search field -->
        <%= f.search_field :query %>
      <% end %>
    ERB
  end
end

class FormHelpersExercise2
  def self.select_helpers
    <<~ERB
      <!-- Select dropdown -->
      <%= f.select :category_id, Category.all.map { |c| [c.name, c.id] } %>

      <!-- Select with option groups -->
      <%= f.select :country, {
        "North America" => ['US', 'Canada', 'Mexico'],
        "Europe" => ['UK', 'France', 'Germany']
      } %>

      <!-- Select with options from model -->
      <%= collection_select :post, :category_id, Category.all, :id, :name %>

      <!-- Radio buttons -->
      <%= f.radio_button :format, 'markdown' %>
      <%= f.label :format_markdown, "Markdown" %>
      <%= f.radio_button :format, 'html' %>
      <%= f.label :format_html, "HTML" %>

      <!-- Checkboxes -->
      <%= f.check_box :published %>
      <%= f.label :published, "Publish this post" %>

      <!-- Multiple select (array) -->
      <%= f.select :tag_ids, Tag.all.map { |t| [t.name, t.id] },
          { multiple: true } %>
    ERB
  end

  def self.collection_helpers
    <<~ERB
      <!-- Collection select (belongs_to) -->
      <%= f.collection_select :user_id, User.all, :id, :name %>

      <!-- Collection checkboxes (has_many) -->
      <%= f.collection_checkboxes :tag_ids, Tag.all, :id, :name %>

      <!-- Collection radio buttons -->
      <%= f.collection_radio_buttons :status, 
          [['Draft', 'draft'], ['Published', 'published']], 
          :first, :last %>

      <!-- Grouped collection select -->
      <%= f.grouped_collection_select :city_id, Country.all, :cities, 
          :name, :id, :name %>
    ERB
  end
end

class FormHelpersExercise3
  def self.form_labels_and_hints
    <<~ERB
      <%= form_with(model: @post) do |f| %>
        <!-- Label -->
        <%= f.label :title %>
        <%= f.text_field :title %>

        <!-- Label with custom text -->
        <%= f.label :body, "Enter your post content:" %>
        <%= f.text_area :body %>

        <!-- Label with attributes -->
        <%= f.label :email, "Email Address", class: "required" %>
        <%= f.email_field :email %>

        <!-- No label (implicit) -->
        <%= f.text_field :title, placeholder: "Post title" %>

        <!-- Help text -->
        <div class="field">
          <%= f.label :slug %>
          <%= f.text_field :slug %>
          <small class="help-text">URL-friendly identifier (auto-generated)</small>
        </div>

        <!-- Field with inline error -->
        <div class="field <%= 'error' if @post.errors[:title].any? %>">
          <%= f.label :title %>
          <%= f.text_field :title %>
          <% if @post.errors[:title].any? %>
            <span class="error-message"><%= @post.errors[:title].join(", ") %></span>
          <% end %>
        </div>
      <% end %>
    ERB
  end
end

class FormHelpersExercise4
  def self.form_buttons_and_submit
    <<~ERB
      <%= form_with(model: @post) do |f| %>
        <div class="actions">
          <!-- Basic submit -->
          <%= f.submit %>

          <!-- Custom submit button -->
          <%= f.submit "Create Post", class: "btn btn-primary" %>

          <!-- Disable button on submit (prevent double-submit) -->
          <%= f.submit "Save", data: { disable_with: "Saving..." } %>

          <!-- Reset button -->
          <%= f.reset "Clear form" %>

          <!-- Cancel link -->
          <%= link_to "Cancel", posts_path %>
        </div>
      <% end %>

      <!-- Button outside form -->
      <%= button_to "Delete", @post, method: :delete, data: { confirm: "Sure?" } %>
    ERB
  end

  def self.form_builder_custom
    <<~RUBY
      # app/helpers/custom_form_builder.rb
      class CustomFormBuilder < ActionView::Helpers::FormBuilder
        def text_field_with_label(attribute, options = {})
          label_text = options.delete(:label) || attribute.to_s.titleize
          @template.content_tag :div, class: "field" do
            label(attribute, label_text) +
            text_field(attribute, options)
          end
        end
      end

      # Usage in view:
      <%= form_with model: @post, builder: CustomFormBuilder do |f| %>
        <%= f.text_field_with_label :title, label: "Post Title" %>
      <% end %>
    RUBY
  end
end

# Solution Functions
def solution_form_basics
  puts FormHelpersExercise1.form_basic_helpers
end

def solution_selects
  puts FormHelpersExercise2.select_helpers
end

if __FILE__ == $0
  puts "===== FORM HELPERS EXERCISES ====="
  solution_form_basics
end
