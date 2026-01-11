require_relative '../exercises'

describe 'Webpack Setup Exercises' do
  describe 'Exercise 1: Webpacker Configuration' do
    it 'has webpacker configuration' do
      config = WebpackSetupExercise1.webpacker_configuration
      expect(config).to include("gem 'webpacker'")
      expect(config).to include('config/webpacker.yml')
      expect(config).to include('babel')
    end

    it 'has javascript modules' do
      modules = WebpackSetupExercise1.javascript_modules
      expect(modules).to include("@rails/ujs")
      expect(modules).to include('import')
      expect(modules).to include('export function')
      expect(modules).to include('turbo:load')
    end
  end

  describe 'Exercise 2: CSS & Optimization' do
    it 'has CSS with webpack' do
      css = WebpackSetupExercise2.css_with_webpack
      expect(css).to include('scss')
      expect(css).to include('~bootstrap')
      expect(css).to include('grid')
      expect(css).to include('--primary-color')
    end

    it 'has webpack optimization' do
      optimization = WebpackSetupExercise2.webpack_optimization
      expect(optimization).to include('webpack.config.js')
      expect(optimization).to include('TerserPlugin')
      expect(optimization).to include('splitChunks')
      expect(optimization).to include('CompressionPlugin')
    end
  end
end
