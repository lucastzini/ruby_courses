require_relative '../exercises'

describe 'Authorization Exercises' do
  describe 'Exercise 1: Simple Authorization' do
    it 'has ownership check' do
      simple = AuthorizationExercise1.simple_authorization
      expect(simple).to include('authorize_user!')
      expect(simple).to include('current_user')
    end

    it 'has role-based authorization' do
      roles = AuthorizationExercise1.role_based_authorization
      expect(roles).to include('enum role:')
      expect(roles).to include('admin?')
      expect(roles).to include('authorize_admin!')
    end
  end

  describe 'Exercise 2: Pundit' do
    it 'has pundit setup' do
      pundit = AuthorizationExercise2.pundit_setup
      expect(pundit).to include("gem 'pundit'")
      expect(pundit).to include('ApplicationPolicy')
    end

    it 'has pundit policies' do
      policies = AuthorizationExercise2.pundit_policies
      expect(policies).to include('class PostPolicy')
      expect(policies).to include('authorize @post')
      expect(policies).to include('policy_scope(Post)')
    end
  end

  describe 'Exercise 3: CanCan' do
    it 'has cancan setup' do
      cancan = AuthorizationExercise3.cancan_setup
      expect(cancan).to include("gem 'cancan'")
      expect(cancan).to include('class Ability')
      expect(cancan).to include('can :manage, :all')
    end

    it 'has cancan controller integration' do
      cancan = AuthorizationExercise3.cancan_setup
      expect(cancan).to include('load_and_authorize_resource')
      expect(cancan).to include('can? :edit, @post')
    end
  end

  describe 'Exercise 4: Attribute & Time-based Authorization' do
    it 'has attribute level control' do
      attrs = AuthorizationExercise4.attribute_level_authorization
      expect(attrs).to include('permitted_attributes')
      expect(attrs).to include('slice(')
    end

    it 'has time-based authorization' do
      time = AuthorizationExercise4.time_based_authorization
      expect(time).to include('1.hour.ago')
      expect(time).to include('5.minutes.ago')
    end
  end
end
