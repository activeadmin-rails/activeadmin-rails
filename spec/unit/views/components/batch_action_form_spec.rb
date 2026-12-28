require 'rails_helper'
require 'active_admin/batch_actions/views/batch_action_form'

RSpec.describe ActiveAdmin::BatchActions::BatchActionForm do
  let(:view) { mock_action_view }

  before do
    config = instance_double(ActiveAdmin::Resource, route_batch_action_path: '/posts/batch_action')
    allow(view).to receive_messages(active_admin_config: config, params: {}, url_options: {}, protect_against_forgery?: false)
  end

  def render_template(source)
    Capybara.string view.render(inline: source, type: :arb)
  end

  it 'renders its content inside the form' do
    html = render_template "batch_action_form { div 'Content', class: 'content' }"

    expect(html).to have_selector('form#collection_selection[action="/posts/batch_action"]', count: 1)
    expect(html).to have_selector('form > input[name=batch_action]', count: 1, visible: :all)
    expect(html).to have_selector('form .content', count: 1)
  end

  it 'renders elements before and after the form once' do
    html = render_template <<-ARB
      div 'Before', class: 'before'
      batch_action_form { div 'Content', class: 'content' }
      div 'After', class: 'after'
    ARB

    expect(html).to have_selector('.before', count: 1)
    expect(html).to have_selector('form', count: 1)
    expect(html).to have_selector('form + .after', count: 1)
    expect(html).to have_selector('.after', count: 1)
  end

  it 'renders elements after the form once when the form is first' do
    html = render_template <<-ARB
      batch_action_form { div 'Content', class: 'content' }
      div 'After', class: 'after'
    ARB

    expect(html).to have_selector('form', count: 1)
    expect(html).to have_selector('.after', count: 1)
  end
end
