require 'active_admin/resource'

module ActiveAdmin
  class Resource
    class BelongsTo

      class TargetNotFound < StandardError
        def initialize(key, namespace)
          super "Could not find #{key} in #{namespace.name} " +
                "with #{namespace.resources.map(&:resource_name)}"
        end
      end

      # The resource which initiated this relationship
      attr_reader :owner

      def initialize(owner, target_name, options = {})
        @owner, @target_name, @options = owner, target_name, options
      end

      # Returns the target resource class or raises an exception if it doesn't exist
      def target
        resource or raise TargetNotFound.new (@options[:class_name] || @target_name.to_s.camelize), namespace
      end

      def resource
        namespace.resources[@options[:class_name]] ||
          namespace.resources[@target_name.to_s.camelize]
      end

      def namespace
        @owner.namespace
      end

      def optional?
        @options[:optional]
      end

      def required?
        !optional?
      end

      # The request param holding the parent's id, e.g. :user_id
      def to_param
        (@options[:param] || :"#{@target_name}_id").to_sym
      end
      alias param to_param

      # The method used to find the parent by its id param
      def finder
        (@options[:finder] || :find).to_sym
      end

      # The class of the parent
      def parent_class
        target.resource_class
      end

      # The name of the instance variable holding the parent, e.g. :user
      def instance_name
        @target_name.to_sym
      end

      # The association used to find the parent when the controller's
      # association chain is scoped (see `scope_to`), e.g. :users
      def collection_name
        @target_name.to_s.pluralize.to_sym
      end
    end
  end
end
