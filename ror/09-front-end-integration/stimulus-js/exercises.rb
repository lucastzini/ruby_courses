# Front-end Integration - Stimulus.js - Exercises
# Master modern Rails JavaScript framework for interactivity

class StimulusJsExercise1
  def self.stimulus_controller_basics
    <<~RUBY
      # Stimulus.js - A modest JavaScript framework for Rails
      # Gemfile
      gem 'stimulus-rails'

      # app/javascript/controllers/hello_controller.js
      import { Controller } from "@hotwired/stimulus"

      export default class extends Controller {
        static targets = ["name"]  // Define targets

        connect() {
          // Called when controller connects to element
          console.log("HelloController connected")
        }

        greet() {
          // Event handler
          const name = this.nameTarget.value
          alert(`Hello, ${name}!`)
        }

        disconnect() {
          // Cleanup
          console.log("HelloController disconnected")
        }
      }

      <!-- app/views/pages/hello.html.erb -->
      <div data-controller="hello">
        <input 
          type="text" 
          data-hello-target="name"
          placeholder="Enter your name">
        <button 
          data-action="click->hello#greet"
          class="btn btn-primary">
          Click Me
        </button>
      </div>

      <!-- Stimulus connects to data-controller
           Targets connect with data-[controller]-target="[name]"
           Actions trigger with data-action="event->controller#method" -->
    RUBY
  end

  def self.stimulus_with_hotwire
    <<~RUBY
      # Stimulus with Turbo for dynamic page updates
      # app/javascript/controllers/posts_controller.js
      import { Controller } from "@hotwired/stimulus"

      export default class extends Controller {
        static targets = ["postsContainer", "form", "loadingSpinner"]
        static values = { postId: Number }

        connect() {
          // Initialize
          this.loadingSpinnerTarget.style.display = "none"
        }

        async loadComments(event) {
          event.preventDefault()
          
          this.loadingSpinnerTarget.style.display = "block"

          try {
            const response = await fetch(
              `/posts/${this.postIdValue}/comments`,
              { headers: { "Accept": "text/vnd.turbo-stream.html" } }
            )
            const html = await response.text()
            Turbo.connectStreamSource(
              new Response(html).body
            )
          } finally {
            this.loadingSpinnerTarget.style.display = "none"
          }
        }

        async submitForm(event) {
          event.preventDefault()

          const formData = new FormData(this.formTarget)
          const response = await fetch(
            this.formTarget.action,
            {
              method: this.formTarget.method,
              body: formData,
              headers: {
                "X-CSRF-Token": this.getCsrfToken()
              }
            }
          )

          if (response.ok) {
            this.formTarget.reset()
            this.dispatch("submitted")
          }
        }

        getCsrfToken() {
          return document.querySelector('[name="csrf-token"]')
                         .getAttribute('content')
        }
      }

      <!-- app/views/posts/show.html.erb -->
      <div data-controller="posts" data-posts-post-id-value="<%= @post.id %>">
        <div data-posts-target="loadingSpinner">Loading...</div>
        
        <div data-posts-target="postsContainer">
          <%= render @post %>
        </div>

        <%= form_with model: @comment, 
            html: { data: { posts_target: "form" } },
            local: false do |f| %>
          <%= f.text_area :body %>
          <%= f.submit "Post Comment", 
              data: { action: "posts#submitForm" } %>
        <% end %>
      </div>
    RUBY
  end
end

class StimulusJsExercise2
  def self.stimulus_element_lifecycle
    <<~RUBY
      # Element lifecycle and debugging
      # app/javascript/controllers/todo_controller.js
      import { Controller } from "@hotwired/stimulus"

      export default class extends Controller {
        static targets = ["list", "input", "items"]
        static classes = ["completed"]
        static values = { 
          filter: String,
          count: Number
        }

        initialize() {
          // Called once per page load
          this.countValue = 0
          this.filterValue = "all"
        }

        connect() {
          // Called when element enters DOM
          console.log("Todo controller connected")
          this.loadTodos()
        }

        disconnect() {
          // Called when element leaves DOM
          console.log("Todo controller disconnected")
        }

        // Watchers - run when values change
        countValueChanged() {
          console.log(`Count changed to: ${this.countValue}`)
          this.updateDisplay()
        }

        filterValueChanged() {
          this.applyFilter()
        }

        async addTodo(event) {
          event.preventDefault()
          const text = this.inputTarget.value

          const response = await fetch("/todos", {
            method: "POST",
            body: JSON.stringify({ text }),
            headers: { 
              "Content-Type": "application/json",
              "X-CSRF-Token": this.getCsrfToken()
            }
          })

          if (response.ok) {
            const todo = await response.json()
            this.appendTodo(todo)
            this.countValue++
            this.inputTarget.value = ""
          }
        }

        appendTodo(todo) {
          const html = `
            <li data-id="${todo.id}" class="todo-item">
              <input type="checkbox" data-action="change->todo#toggleComplete">
              <span>${todo.text}</span>
              <button data-action="click->todo#deleteTodo">Delete</button>
            </li>
          `
          this.listTarget.insertAdjacentHTML("beforeend", html)
        }

        toggleComplete(event) {
          event.currentTarget.parentElement.classList.toggle(
            this.completedClass
          )
        }

        deleteTodo(event) {
          event.currentTarget.parentElement.remove()
          this.countValue--
        }

        loadTodos() {
          // Initial load
          fetch("/todos.json")
            .then(r => r.json())
            .then(todos => todos.forEach(t => this.appendTodo(t)))
        }

        getCsrfToken() {
          return document.querySelector('[name="csrf-token"]')
                         .getAttribute('content')
        }
      }

      <!-- app/views/todos/index.html.erb -->
      <div data-controller="todo" 
           data-todo-filter-value="all"
           data-todo-count-value="0"
           data-todo-completed-class="completed">
        
        <h2>Todos (<span data-todo-target="count">0</span>)</h2>

        <form data-action="submit->todo#addTodo">
          <input type="text" 
                 data-todo-target="input"
                 placeholder="Add a todo">
          <button type="submit" class="btn btn-primary">Add</button>
        </form>

        <ul class="list-group" data-todo-target="list">
          <!-- Todos loaded dynamically -->
        </ul>

        <div class="mt-3">
          <button data-action="click->todo#filterAll">All</button>
          <button data-action="click->todo#filterActive">Active</button>
          <button data-action="click->todo#filterCompleted">Completed</button>
        </div>
      </div>
    RUBY
  end
end

# Solution Functions
def solution_stimulus_basics
  puts StimulusJsExercise1.stimulus_controller_basics
end

def solution_stimulus_hotwire
  puts StimulusJsExercise1.stimulus_with_hotwire
end

if __FILE__ == $0
  puts "===== STIMULUS.JS EXERCISES ====="
  solution_stimulus_basics
end
