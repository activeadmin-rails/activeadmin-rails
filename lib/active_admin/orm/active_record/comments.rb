require 'active_admin/orm/active_record/comments/views'
require 'active_admin/orm/active_record/comments/namespace_helper'
require 'active_admin/orm/active_record/comments/resource_helper'
require 'active_admin/orm/active_record/comments/controller'

# Add the comments configuration
ActiveAdmin::Application.inheritable_setting :comments,                   true
ActiveAdmin::Application.inheritable_setting :comments_registration_name, 'Comment'
ActiveAdmin::Application.inheritable_setting :comments_order,             "created_at ASC"
ActiveAdmin::Application.inheritable_setting :comments_menu,              {}

# Insert helper modules
ActiveAdmin::Namespace.send :include, ActiveAdmin::Comments::NamespaceHelper
ActiveAdmin::Resource.send  :include, ActiveAdmin::Comments::ResourceHelper

# Load the model as soon as it's referenced. By that point, Rails & Kaminari will be ready
ActiveAdmin.autoload :Comment, 'active_admin/orm/active_record/comments/comment'

# Hint i18n-tasks about model and attribute translations used by default install
# i18n-tasks-use t('activerecord.models.comment')
# i18n-tasks-use t('activerecord.models.active_admin/comment')
# i18n-tasks-use t('activerecord.attributes.active_admin/comment.author_type')
# i18n-tasks-use t('activerecord.attributes.active_admin/comment.body')
# i18n-tasks-use t('activerecord.attributes.active_admin/comment.created_at')
# i18n-tasks-use t('activerecord.attributes.active_admin/comment.namespace')
# i18n-tasks-use t('activerecord.attributes.active_admin/comment.resource_type')
# i18n-tasks-use t('activerecord.attributes.active_admin/comment.updated_at')
# i18n-tasks-use t('active_admin.scopes.all')

# Walk through all the loaded namespaces after they're loaded
ActiveAdmin.after_load do |app|
  app.namespaces.each do |namespace|
    config = namespace.register ActiveAdmin::Comment, as: namespace.comments_registration_name

    config.controller.include ActiveAdmin::Comments::Controller

    config.menu_item_options = namespace.comments ? namespace.comments_menu : false

    config.comments      = false # Don't allow comments on comments
    config.batch_actions = false # The default destroy batch action isn't showing up anyway...

    config.scope :all, show_count: false
    # Register a scope for every namespace that exists.
    # The current namespace will be the default scope.
    app.namespaces.map(&:name).each do |name|
      config.scope name, default: namespace.name == name do |scope|
        scope.where namespace: name.to_s
      end
    end

    config.permitted_attr_names = [:body, :namespace, :resource_id, :resource_type]

    config.set_page_presenter :index, ActiveAdmin::PagePresenter.new(as: :table) {
      column I18n.t('active_admin.comments.resource_type'), :resource_type
      column I18n.t('active_admin.comments.author_type'),   :author_type
      column I18n.t('active_admin.comments.resource'),      :resource
      column I18n.t('active_admin.comments.author'),        :author
      column I18n.t('active_admin.comments.body'),          :body
      column I18n.t('active_admin.comments.created_at'),    :created_at
      actions
    }
  end
end
