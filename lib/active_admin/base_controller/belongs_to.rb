module ActiveAdmin
  class BaseController < ::ApplicationController

    # Loads the parent of a resource or page registered with `belongs_to`,
    # and builds the association chain resources are found through.
    module BelongsTo
      extend ActiveSupport::Concern

      OPTIONS = [:optional, :class_name, :param, :finder].freeze

      included do
        helper_method :parent, :parent?, :association_chain
      end

      class_methods do
        # The parent is configured by the resource's `belongs_to`.
        def belongs_to(target, options = {})
          if options.key?(:param) || options.key?('param')
            Deprecation.warn "The belongs_to :param option is deprecated and will be removed in a future " \
                             "version: nested routes always use the parent resource's id param"
          end

          unsupported = options.keys.map(&:to_sym) - OPTIONS
          return if unsupported.empty?

          raise ArgumentError, "Unsupported belongs_to option(s): #{unsupported.map(&:inspect).join(', ')}"
        end
      end

      protected

      # @return [Boolean] true if the request has a parent
      def parent?
        return false unless active_admin_config.belongs_to?

        belongs_to_config.required? || params[belongs_to_config.param].present?
      end

      # @return the parent of the current request, or nil
      def parent
        association_chain.last if parent?
      end

      # The chain of objects resources are found through: the object
      # returned by `begin_of_association_chain`, followed by the parent.
      def association_chain
        @association_chain ||= begin
          chain = [begin_of_association_chain].compact
          chain << find_parent(chain.last) if parent?
          chain.freeze
        end
      end

      # Override to scope the association chain to an object.
      def begin_of_association_chain
        nil
      end

      private

      def belongs_to_config
        active_admin_config.belongs_to_config
      end

      def find_parent(scope)
        instance_name = :"@#{belongs_to_config.instance_name}"
        return instance_variable_get(instance_name) if instance_variable_defined?(instance_name)

        scope = scope ? scope.public_send(belongs_to_config.collection_name) : belongs_to_config.parent_class
        instance_variable_set(instance_name, scope.public_send(belongs_to_config.finder, params[belongs_to_config.param]))
      end
    end
  end
end
