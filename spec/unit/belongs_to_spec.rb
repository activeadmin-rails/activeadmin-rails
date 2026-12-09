require 'rails_helper'

RSpec.describe ActiveAdmin::Resource::BelongsTo do
  before do
    load_resources do
      ActiveAdmin.register User
      ActiveAdmin.register Post do belongs_to :user end
    end
  end

  let(:namespace) { ActiveAdmin.application.namespace(:admin) }
  let(:user_config){ ActiveAdmin.register User }
  let(:post_config){ ActiveAdmin.register Post do belongs_to :user end }
  let(:belongs_to){ post_config.belongs_to_config }

  it "should have an owner" do
    expect(belongs_to.owner).to eq post_config
  end

  describe "finding the target" do
    context "when the resource has been registered" do
      it "should return the target resource" do
        expect(belongs_to.target).to eq user_config
      end
    end

    context "when the resource has not been registered" do
      let(:belongs_to){ ActiveAdmin::Resource::BelongsTo.new post_config, :missing }

      it "should raise a ActiveAdmin::BelongsTo::TargetNotFound" do
        expect {
          belongs_to.target
        }.to raise_error(ActiveAdmin::Resource::BelongsTo::TargetNotFound)
      end
    end

    context "when the resource is on a namespace" do
      let(:blog_post_config){ ActiveAdmin.register Blog::Post do; end }
      let(:belongs_to) { ActiveAdmin::Resource::BelongsTo.new blog_post_config, :blog_author, class_name: "Blog::Author" }
      before do
        class Blog::Author
          include ActiveModel::Naming
        end
        @blog_author_config = ActiveAdmin.register Blog::Author do; end
      end
      it "should return the target resource" do
        expect(belongs_to.target).to eq @blog_author_config
      end
    end
  end

  describe "parent lookup" do
    it "defaults to finding the target class by its id param" do
      expect(belongs_to.param).to eq :user_id
      expect(belongs_to.finder).to eq :find
      expect(belongs_to.parent_class).to eq User
      expect(belongs_to.instance_name).to eq :user
      expect(belongs_to.collection_name).to eq :users
    end

    it "accepts a param and finder" do
      belongs_to = ActiveAdmin::Resource::BelongsTo.new post_config, :user, param: :owner_id, finder: :find_by_name!
      expect(belongs_to.param).to eq :owner_id
      expect(belongs_to.to_param).to eq :owner_id
      expect(belongs_to.finder).to eq :find_by_name!
    end
  end

  describe "controller options" do
    it "warns about options it does not support" do
      expect(ActiveAdmin::Deprecation).to receive(:warn).with(/:collection_name/)
      ActiveAdmin.register(Post) { belongs_to :user, collection_name: :users }
    end

    it "does not warn about options it supports" do
      expect(ActiveAdmin::Deprecation).not_to receive(:warn)
      ActiveAdmin.register(Post) { belongs_to :user, optional: true, class_name: 'User', finder: :find }
    end

    it "warns about the param option" do
      expect(ActiveAdmin::Deprecation).to receive(:warn).with(/:param option is deprecated/)
      ActiveAdmin.register(Post) { belongs_to :user, param: :user_id }
    end
  end

  it "should be optional" do
    belongs_to = ActiveAdmin::Resource::BelongsTo.new post_config, :user, optional: true
    expect(belongs_to).to be_optional
  end

  describe "controller" do
    let(:controller) { post_config.controller.new }
    let(:http_params) { {user_id: user.id} }
    let(:user) { User.create! }

    before do
      request = double 'Request', format: 'application/json'
      allow(controller).to receive(:params) { ActionController::Parameters.new(http_params) }
      allow(controller).to receive(:request){ request }
    end

    it 'should be able to access the collection' do
      expect(controller.send :collection).to be_a ActiveRecord::Relation

    end
    it 'should be able to build a new resource' do
      expect(controller.send :build_resource).to be_a Post
    end
  end
end
