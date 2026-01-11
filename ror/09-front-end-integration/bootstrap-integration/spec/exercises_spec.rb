require_relative '../exercises'

describe 'Bootstrap Integration Exercises' do
  describe 'Exercise 1: Setup & Navbar' do
    it 'has bootstrap gem' do
      setup = BootstrapIntegrationExercise1.bootstrap_setup
      expect(setup).to include("gem 'bootstrap'")
      expect(setup).to include("@import 'bootstrap'")
      expect(setup).to include('meta name="viewport"')
    end

    it 'has navbar' do
      navbar = BootstrapIntegrationExercise1.bootstrap_navbar
      expect(navbar).to include('navbar-expand-lg')
      expect(navbar).to include('navbar-toggler')
      expect(navbar).to include('dropdown')
    end
  end

  describe 'Exercise 2: Responsive & Forms' do
    it 'has responsive grid' do
      grid = BootstrapIntegrationExercise2.responsive_grid
      expect(grid).to include('col-lg-')
      expect(grid).to include('col-md-')
      expect(grid).to include('col-sm-')
      expect(grid).to include('responsive breakpoints')
    end

    it 'has form styling' do
      forms = BootstrapIntegrationExercise2.bootstrap_forms
      expect(forms).to include('form-control')
      expect(forms).to include('form-select')
      expect(forms).to include('form-check')
      expect(forms).to include('alert alert-danger')
    end
  end
end
