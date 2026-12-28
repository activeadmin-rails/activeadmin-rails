require 'rails_helper'

RSpec.describe ActiveAdmin::ViewHelpers::FormHelper do

  describe '.active_admin_form_for' do
    let(:view) { mock_action_view }
    let(:resource) { double 'resource' }
    let(:default_options) { { builder: ActiveAdmin::FormBuilder } }

    it 'calls semantic_form_for with the ActiveAdmin form builder' do
      expect(view).to receive(:semantic_form_for).with(resource, { builder: ActiveAdmin::FormBuilder }).and_return('<form></form>')
      view.active_admin_form_for(resource)
    end

    it 'allows the form builder to be customized' do
      # We can't use a stub here because options gets marshalled, and a new
      # instance built. Any constant will work.
      custom_builder = Object
      expect(view).to receive(:semantic_form_for).with(resource, { builder: custom_builder }).and_return('<form></form>')
      view.active_admin_form_for(resource, builder: custom_builder)
    end

    context 'in an ERB template' do
      let(:category) { Category.new { |c| c.posts.build } }

      def render_form(resource, body)
        allow(view).to receive(:protect_against_forgery?) { false }
        template = "<%= active_admin_form_for(resource, url: '/') do |f| #{body} end %>"
        Capybara.string view.render(inline: template, locals: { resource: resource })
      end

      it 'renders an input following an inputs block once, inside the form' do
        html = render_form Post.new, 'f.inputs { f.input :title }; f.input :body'

        expect(html).to have_selector('input[name="post[title]"]', count: 1)
        expect(html).to have_selector('textarea', count: 1)
        expect(html).to have_selector('form textarea[name="post[body]"]', count: 1)
      end

      it 'renders has_many once, inside the form' do
        html = render_form category, 'f.has_many(:posts) { |p| p.input :title; p.input :body }'

        expect(html).to have_selector('.has_many_container', count: 1)
        expect(html).to have_selector('form > .has_many_container input[name="category[posts_attributes][0][title]"]', count: 1)
        expect(html).to have_selector('form > .has_many_container textarea[name="category[posts_attributes][0][body]"]', count: 1)
      end

      it 'renders an input following has_many once, inside the form' do
        html = render_form category, 'f.has_many(:posts) { |p| p.input :title }; f.input :name'

        expect(html).to have_selector('input[name="category[name]"]', count: 1)
        expect(html).to have_selector('form > li > input[name="category[name]"]', count: 1)
      end
    end
  end

  describe 'active_admin_form_for in an Arbo template' do
    let(:view) { mock_action_view }

    it 'renders elements following the form once' do
      allow(view).to receive(:protect_against_forgery?) { false }
      html = Capybara.string view.render(inline: <<-ARB, type: :arb)
        active_admin_form_for(Post.new, url: '/') { |f| f.inputs { f.input :title } }
        div 'After', class: 'after'
        para 'Last', class: 'last'
      ARB

      expect(html).to have_selector('form', count: 1)
      expect(html).to have_selector('form + div.after', count: 1)
      expect(html).to have_selector('.after', count: 1)
      expect(html).to have_selector('.last', count: 1)
    end
  end

  describe ".hidden_field_tags_for" do
    let(:view) { mock_action_view }

    it "should render hidden field tags for params" do
      html = Capybara.string view.hidden_field_tags_for(ActionController::Parameters.new(scope: "All", filter: "None"))
      expect(html).to have_selector("input#hidden_active_admin_scope[name=scope][type=hidden][value=All]", visible: false)
      expect(html).to have_selector("input#hidden_active_admin_filter[name=filter][type=hidden][value=None]", visible: false)
    end

    it "should generate not default id for hidden input" do
      expect(view.hidden_field_tags_for(ActionController::Parameters.new(scope: "All"))[/id="([^"]+)"/, 1]).to_not eq "scope"
    end

    it "should filter out the field passed via the option :except" do
      html = Capybara.string view.hidden_field_tags_for(ActionController::Parameters.new(scope: "All", filter: "None"), except: :filter)
      expect(html).to have_selector("input#hidden_active_admin_scope[name=scope][type=hidden][value=All]", visible: false)
    end
  end
end
