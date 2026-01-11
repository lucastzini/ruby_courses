# Front-end Integration - Webpack Setup - Exercises
# Master modern asset bundling and JavaScript module management

class WebpackSetupExercise1
  def self.webpacker_configuration
    <<~RUBY
      # Webpacker - JavaScript bundler for Rails
      # Gemfile
      gem 'webpacker', '~> 5.0'

      # config/webpacker.yml
      default: &default
        source_path: app/javascript
        source_entry_path: packs
        public_root_path: public
        public_output_path: packs
        cache_path: tmp/webpacker
        webpack_compile_output: true

        # Babel configuration for modern JavaScript
        babel:
          presets:
            - ['@babel/preset-env', { modules: false }]
            - '@babel/preset-react'
          plugins:
            - '@babel/plugin-proposal-class-properties'
            - '@babel/plugin-syntax-dynamic-import'

      development:
        <<: *default
        compile: true
        cache_manifest: false
        webpack_dev_server:
          host: localhost
          port: 3035
          https: false

      production:
        <<: *default
        compile: true
        cache_manifest: true
        public_output_path: packs

      # package.json scripts
      "scripts": {
        "build": "webpack",
        "build:prod": "NODE_ENV=production webpack --mode production",
        "dev-server": "webpack-dev-server --mode development",
        "watch": "webpack --watch --mode development"
      }
    RUBY
  end

  def self.javascript_modules
    <<~RUBY
      # app/javascript/packs/application.js
      import Rails from '@rails/ujs'
      import * as ActiveStorage from '@rails/activestorage'
      import 'channels'
      import '../stylesheets/application.scss'

      // Import custom modules
      import { initializeComments } from '../modules/comments'
      import { setupNavigation } from '../modules/navigation'
      import { initializeSearch } from '../modules/search'

      Rails.start()
      ActiveStorage.start()

      // Initialize when DOM is ready
      document.addEventListener('DOMContentLoaded', () => {
        initializeComments()
        setupNavigation()
        initializeSearch()
      })

      // Turbo events
      import { Turbo } from '@hotwired/turbo-rails'

      document.addEventListener('turbo:load', () => {
        // Page loaded via Turbo
        console.log('Page loaded')
      })

      document.addEventListener('turbo:visit', () => {
        // Before page transition
        console.log('Visiting page')
      })

      // app/javascript/modules/comments.js
      export function initializeComments() {
        const commentForm = document.getElementById('comment-form')
        if (commentForm) {
          commentForm.addEventListener('submit', handleCommentSubmit)
        }
      }

      async function handleCommentSubmit(event) {
        event.preventDefault()
        const formData = new FormData(event.target)
        
        const response = await fetch(event.target.action, {
          method: 'POST',
          body: formData,
          headers: {
            'X-CSRF-Token': document.querySelector('[name="csrf-token"]')
                                     .getAttribute('content')
          }
        })

        if (response.ok) {
          event.target.reset()
          console.log('Comment posted!')
        }
      }

      // app/javascript/modules/search.js
      import debounce from 'lodash/debounce'

      export function initializeSearch() {
        const searchInput = document.getElementById('search-input')
        if (searchInput) {
          searchInput.addEventListener('input', 
            debounce(handleSearch, 300)
          )
        }
      }

      async function handleSearch(event) {
        const query = event.target.value
        if (query.length < 2) return

        const response = await fetch(`/search?q=${query}`)
        const results = await response.json()
        displayResults(results)
      }

      function displayResults(results) {
        // Update UI with results
      }
    RUBY
  end
end

class WebpackSetupExercise2
  def self.css_with_webpack
    <<~RUBY
      # app/javascript/stylesheets/application.scss
      // Import Bootstrap
      @import '~bootstrap/scss/bootstrap';

      // Import custom styles
      @import './components/navbar';
      @import './components/cards';
      @import './pages/posts';
      @import './utilities/spacing';

      // Global styles
      :root {
        --primary-color: #007bff;
        --secondary-color: #6c757d;
      }

      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }

      body {
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto;
        line-height: 1.6;
        color: #333;
      }

      // app/javascript/stylesheets/components/navbar.scss
      .navbar {
        background: linear-gradient(135deg, var(--primary-color), #0056b3);
        box-shadow: 0 2px 4px rgba(0,0,0,0.1);

        .navbar-brand {
          font-weight: bold;
          font-size: 1.5rem;
          color: white !important;
        }

        .nav-link {
          color: rgba(255,255,255,0.9) !important;
          transition: color 0.3s;

          &:hover {
            color: white !important;
          }
        }
      }

      // app/javascript/stylesheets/pages/posts.scss
      .posts-container {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
        gap: 2rem;
        padding: 2rem;

        .post-card {
          border: 1px solid #ddd;
          border-radius: 8px;
          overflow: hidden;
          transition: transform 0.3s, box-shadow 0.3s;

          &:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 12px rgba(0,0,0,0.15);
          }

          .post-title {
            padding: 1rem;
            font-size: 1.25rem;
            font-weight: bold;
          }

          .post-body {
            padding: 1rem;
            color: #666;
          }
        }
      }

      // CSS Modules
      // app/javascript/stylesheets/modules/button.module.scss
      .primary {
        background-color: var(--primary-color);
        color: white;
        padding: 0.5rem 1rem;
        border: none;
        border-radius: 4px;
        cursor: pointer;

        &:hover {
          opacity: 0.9;
        }
      }

      .secondary {
        background-color: var(--secondary-color);
        color: white;
        padding: 0.5rem 1rem;
        border: none;
        border-radius: 4px;
        cursor: pointer;
      }
    RUBY
  end

  def self.webpack_optimization
    <<~RUBY
      # webpack.config.js advanced optimizations
      const path = require('path');
      const webpack = require('webpack');
      const TerserPlugin = require('terser-webpack-plugin');
      const CompressionPlugin = require('compression-webpack-plugin');

      module.exports = (env, argv) => {
        const isProduction = argv.mode === 'production';

        return {
          mode: isProduction ? 'production' : 'development',
          entry: './app/javascript/packs/application.js',
          output: {
            path: path.resolve(__dirname, 'public/packs'),
            filename: isProduction 
              ? '[name]-[contenthash].js'
              : '[name].js',
            publicPath: '/packs/'
          },

          optimization: {
            minimizer: isProduction ? [new TerserPlugin()] : [],
            splitChunks: {
              chunks: 'all',
              cacheGroups: {
                vendors: {
                  test: /[\\/]node_modules[\\/]/,
                  name: 'vendors',
                  priority: 10
                },
                common: {
                  minChunks: 2,
                  priority: 5,
                  reuseExistingChunk: true
                }
              }
            }
          },

          plugins: isProduction ? [
            new CompressionPlugin({
              algorithm: 'gzip',
              test: /\.(js|css)$/,
              threshold: 1024,
              minRatio: 0.8
            })
          ] : [],

          module: {
            rules: [
              {
                test: /\.js$/,
                exclude: /node_modules/,
                use: {
                  loader: 'babel-loader',
                  options: {
                    cacheDirectory: true
                  }
                }
              },
              {
                test: /\.scss$/,
                use: ['style-loader', 'css-loader', 'sass-loader']
              },
              {
                test: /\.(png|jpg|gif|svg)$/,
                use: {
                  loader: 'file-loader',
                  options: {
                    name: '[name]-[hash].[ext]'
                  }
                }
              }
            ]
          }
        };
      };

      # Commands
      # Development with hot reload
      yarn dev-server

      # Production build with optimization
      yarn build:prod

      # Watch for changes
      yarn watch
    RUBY
  end
end

# Solution Functions
def solution_webpacker
  puts WebpackSetupExercise1.webpacker_configuration
end

def solution_modules
  puts WebpackSetupExercise1.javascript_modules
end

if __FILE__ == $0
  puts "===== WEBPACK SETUP EXERCISES ====="
  solution_webpacker
end
