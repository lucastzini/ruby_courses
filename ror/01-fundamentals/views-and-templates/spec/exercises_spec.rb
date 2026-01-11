require_relative '../exercises'

describe 'Views & Templates Exercises' do
  describe 'Exercise 1: ERB Basics' do
    it 'has output tag' do
      erb = ViewsExercise1.erb_basics
      expect(erb).to include('<%=')
    end

    it 'has execution tag without output' do
      erb = ViewsExercise1.erb_basics
      expect(erb).to include('<% @posts.each')
    end

    it 'has conditionals' do
      erb = ViewsExercise1.erb_basics
      expect(erb).to include('<% if')
      expect(erb).to include('<% unless')
    end

    it 'has safe navigation' do
      erb = ViewsExercise1.erb_basics
      expect(erb).to include('&.')
      expect(erb).to include('||')
    end
  end

  describe 'Exercise 1: Form Helpers' do
    it 'has form_with' do
      forms = ViewsExercise1.form_helpers
      expect(forms).to include('form_with')
      expect(forms).to include('(model: @post')
    end

    it 'has various field types' do
      forms = ViewsExercise1.form_helpers
      expect(forms).to include('f.text_field')
      expect(forms).to include('f.text_area')
      expect(forms).to include('f.check_box')
      expect(forms).to include('f.select')
    end

    it 'has error handling' do
      errors = ViewsExercise1.error_handling
      expect(errors).to include('errors.any?')
      expect(errors).to include('full_messages')
      expect(errors).to include('pluralize')
    end
  end

  describe 'Exercise 2: Link Helpers' do
    it 'has link_to usage' do
      links = ViewsExercise2.link_helpers
      expect(links).to include("link_to 'Home'")
      expect(links).to include('post_path')
    end

    it 'has various link options' do
      links = ViewsExercise2.link_helpers
      expect(links).to include('class:')
      expect(links).to include('method: :delete')
      expect(links).to include("data: { confirm:")
    end

    it 'has path vs url explanation' do
      explanation = ViewsExercise2.path_vs_url
      expect(explanation).to include('path_helper')
      expect(explanation).to include('url_helper')
    end

    it 'has active link helper' do
      helper = ViewsExercise2.active_link_helper
      expect(helper).to include('active_class')
      expect(helper).to include('current_page?')
    end
  end

  describe 'Exercise 3: Partials' do
    it 'has simple partial' do
      partial = ViewsExercise3.simple_partial
      expect(partial).to include('_post.html.erb')
      expect(partial).to include('post.title')
    end

    it 'has partial usage patterns' do
      usage = ViewsExercise3.partial_usage
      expect(usage).to include("render 'post'")
      expect(usage).to include('render @posts')
      expect(usage).to include('render \'shared/notice\'')
    end

    it 'has nested partials' do
      nested = ViewsExercise3.nested_partial
      expect(nested).to include('_list.html.erb')
      expect(nested).to include('_comment.html.erb')
    end
  end

  describe 'Exercise 4: Layouts' do
    it 'has layout structure' do
      layout = ViewsExercise4.layout_structure
      expect(layout).to include('<!DOCTYPE html>')
      expect(layout).to include('<%= yield %>')
      expect(layout).to include('csrf_meta_tags')
    end

    it 'has navbar and footer partials' do
      layout = ViewsExercise4.layout_structure
      expect(layout).to include("render 'shared/navbar'")
      expect(layout).to include("render 'shared/footer'")
    end

    it 'has notice and alert messages' do
      layout = ViewsExercise4.layout_structure
      expect(layout).to include('if notice')
      expect(layout).to include('if alert')
    end

    it 'has custom layout example' do
      custom = ViewsExercise4.custom_layout
      expect(custom).to include("layout 'admin'")
    end

    it 'has conditional layout' do
      conditional = ViewsExercise4.conditional_layout
      expect(conditional).to include('choose_layout')
      expect(conditional).to include('action_name')
    end
  end

  describe 'Exercise 5: Template Helpers' do
    it 'has string helpers' do
      helpers = ViewsExercise5.template_helpers
      expect(helpers).to include('truncate')
      expect(helpers).to include('pluralize')
    end

    it 'has number helpers' do
      helpers = ViewsExercise5.template_helpers
      expect(helpers).to include('number_to_currency')
      expect(helpers).to include('number_to_percentage')
    end

    it 'has date helpers' do
      helpers = ViewsExercise5.template_helpers
      expect(helpers).to include('time_ago_in_words')
      expect(helpers).to include('strftime')
    end

    it 'has tag helpers' do
      helpers = ViewsExercise5.template_helpers
      expect(helpers).to include('tag.div')
      expect(helpers).to include('content_tag')
    end
  end

  describe 'Exercise 6: Custom Helpers' do
    it 'has custom helper methods' do
      helper = ViewsExercise6.custom_helper
      expect(helper).to include('def post_status_badge')
      expect(helper).to include('def post_author_link')
      expect(helper).to include('def active_if_current')
    end

    it 'uses tag helpers in custom methods' do
      helper = ViewsExercise6.custom_helper
      expect(helper).to include('tag.span')
      expect(helper).to include('link_to')
    end

    it 'has helper tests' do
      tests = ViewsExercise6.helper_testing
      expect(tests).to include('describe PostsHelper')
      expect(tests).to include('post_status_badge')
    end
  end
end
