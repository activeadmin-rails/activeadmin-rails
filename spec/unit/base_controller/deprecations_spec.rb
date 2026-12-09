require 'rails_helper'

RSpec.describe ActiveAdmin::BaseController::Deprecations do
  let(:deprecated) { ActiveAdmin::BaseController::Deprecations::DEPRECATED_CLASS_METHODS.keys + [:has_scope] }

  # Stands in for the class methods the deprecated ones are handed to.
  let(:parent_class) do
    names = deprecated
    Class.new do
      names.each do |name|
        define_singleton_method(name) { |*args, **options| [name, args, options] }
      end
    end
  end

  let(:controller_class) { Class.new(parent_class) { extend ActiveAdmin::BaseController::Deprecations } }

  ActiveAdmin::BaseController::Deprecations::DEPRECATED_CLASS_METHODS.each_key do |name|
    it "warns about `#{name}` and calls it" do
      expect(ActiveAdmin::Deprecation).to receive(:warn).with(/`#{name}` is deprecated/)
      expect(controller_class.send(name, :user, foo: :bar)).to eq [name, [:user], { foo: :bar }]
    end
  end

  it 'warns about `has_scope` and calls it' do
    expect(ActiveAdmin::Deprecation).to receive(:warn).with(/will not apply `has_scope` scopes/)
    expect(controller_class.has_scope(:published, type: :boolean)).to eq [:has_scope, [:published], { type: :boolean }]
  end

  it 'handles the deprecated class methods of Active Admin controllers' do
    ActiveAdmin::BaseController::Deprecations::DEPRECATED_CLASS_METHODS.each_key do |name|
      expect(ActiveAdmin::ResourceController.method(name).owner).to eq described_class
      expect(ActiveAdmin::PageController.method(name).owner).to eq described_class
    end
  end

  describe 'defaults' do
    let(:resource_controller) do
      load_resources { ActiveAdmin.register(Post) }
      Admin::PostsController
    end

    it 'warns about keys other than finder' do
      expect(ActiveAdmin::Deprecation).to receive(:warn).with(/`defaults collection_name:` is deprecated/)
      resource_controller.defaults collection_name: :posts
    end

    it 'does not warn when given no keys' do
      expect(ActiveAdmin::Deprecation).not_to receive(:warn)
      resource_controller.defaults({})
    end
  end
end
