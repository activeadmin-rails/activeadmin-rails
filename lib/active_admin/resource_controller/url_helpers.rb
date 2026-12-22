module ActiveAdmin
  class ResourceController < BaseController

    # URL helpers for the current resource, its collection and its parent,
    # following the routes Active Admin defines for the resource:
    #
    #   # /admin/users/1/posts
    #   collection_path          # => "/admin/users/1/posts"
    #   new_resource_path        # => "/admin/users/1/posts/new"
    #   resource_path            # => "/admin/users/1/posts/#{@post.to_param}"
    #   resource_path(post)      # => "/admin/users/1/posts/#{post.to_param}"
    #   edit_resource_path(post) # => "/admin/users/1/posts/#{post.to_param}/edit"
    #   parent_path              # => "/admin/users/1"
    #
    # Each has a `_url` counterpart. Called without a resource, member helpers
    # use the resource already loaded for the current action.
    module UrlHelpers
      extend ActiveSupport::Concern

      HELPERS = [
        :collection_path, :collection_url,
        :new_resource_path, :new_resource_url,
        :resource_path, :resource_url,
        :edit_resource_path, :edit_resource_url,
        :parent_path, :parent_url,
        :smart_resource_url, :smart_collection_url
      ].freeze

      included do
        helper_method(*HELPERS)
      end

      protected

      def collection_path(options = {})
        resource_route(nil, :collection, :path, nil, options)
      end

      def collection_url(options = {})
        resource_route(nil, :collection, :url, nil, options)
      end

      def new_resource_path(options = {})
        resource_route(:new, :instance, :path, nil, options)
      end

      def new_resource_url(options = {})
        resource_route(:new, :instance, :url, nil, options)
      end

      def resource_path(*args)
        member_route(nil, :path, args)
      end

      def resource_url(*args)
        member_route(nil, :url, args)
      end

      def edit_resource_path(*args)
        member_route(:edit, :path, args)
      end

      def edit_resource_url(*args)
        member_route(:edit, :url, args)
      end

      def parent_path(options = {})
        parent_route(:path, options)
      end

      def parent_url(options = {})
        parent_route(:url, options)
      end

      # URL to redirect to after creating or updating a resource.
      def smart_resource_url
        if action_methods.include?('show')
          resource_url
        else
          smart_collection_url
        end
      end

      # URL to redirect to after destroying a resource.
      def smart_collection_url
        if action_methods.include?('index')
          collection_url
        elsif nested_route?
          parent_url
        else
          root_url
        end
      end

      private

      def member_route(action, suffix, args)
        options = args.extract_options!
        instance = args.first || get_resource_ivar
        resource_route(action, :instance, suffix, instance, options)
      end

      # @param action [Symbol, nil] :new, :edit or nil
      # @param kind [Symbol] :collection or :instance
      # @param suffix [Symbol] :path or :url
      def resource_route(action, kind, suffix, instance, options)
        name = kind == :collection ? collection_route_name : active_admin_config.route_instance_name
        segments = [action, active_admin_config.route_prefix]
        segments << parent_route_segment if nested_route?
        segments << name << suffix

        args = []
        args << parent_route_param if nested_route?
        args << instance if instance
        send segments.compact.join('_'), *args, options.to_h
      end

      def parent_route(suffix, options)
        return unless nested_route?

        name = [active_admin_config.route_prefix, parent_route_segment, suffix].compact.join('_')
        send name, parent_route_param, options.to_h
      end

      def collection_route_name
        name = active_admin_config.route_collection_name
        active_admin_config.route_uncountable? ? :"#{name}_index" : name
      end

      # Routes are nested under a required parent, or under an optional parent
      # when the request has one.
      def nested_route?
        return false unless active_admin_config.belongs_to?

        active_admin_config.belongs_to_config.required? || parent_route_param.present?
      end

      def parent_route_segment
        active_admin_config.belongs_to_config.target.resource_name.singular
      end

      def parent_route_param
        params[:"#{parent_route_segment}_id"]
      end
    end
  end
end
