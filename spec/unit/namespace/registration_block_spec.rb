require 'rails_helper'

RSpec.describe ActiveAdmin::Namespace, "registration blocks without activeadmin-dsl" do
  let(:application) { ActiveAdmin::Application.new }
  let(:namespace) { ActiveAdmin::Namespace.new(application, :admin) }

  # The core implementation, beneath the registration DSL's NamespaceExtension.
  def core_method(name)
    ActiveAdmin::Namespace.instance_method(name).super_method.tap do |method|
      expect(method.owner).to eq ActiveAdmin::Namespace
    end
  end

  it "raises for a resource registration block" do
    expect { core_method(:parse_registration_block).bind_call(namespace, double) {} }
      .to raise_error ActiveAdmin::DependencyError, /activeadmin-dsl/
  end

  it "raises for a page registration block" do
    expect { core_method(:parse_page_registration_block).bind_call(namespace, double) {} }
      .to raise_error ActiveAdmin::DependencyError, /activeadmin-dsl/
  end
end
