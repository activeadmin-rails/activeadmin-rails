module ActiveAdmin
  class ResourceController < BaseController

    # This module deals with scoping entire controllers to a relation
    module Scoping
      extend ActiveSupport::Concern

      protected

      # Allows the scope to be defined in the active admin configuration.
      #
      # If scope_to is a proc, we eval it, otherwise we call the method on the controller.
      #
      # Collection can be scoped conditionally with an :if or :unless proc.
      def begin_of_association_chain
        return nil unless active_admin_config.scope_to?(self)
        StringSymbolOrProcSetting.new(active_admin_config.scope_to_method).value(self)
      end

      # Returns the method for the association chain: the scope_to option's
      # association method, or the resource's collection name.
      def method_for_association_chain
        active_admin_config.scope_to_association_method || active_admin_config.route_collection_name
      end

      # The relation resources are found in and built from: the association
      # at the end of the association chain, or the resource class.
      def end_of_association_chain
        if (chain = association_chain.last)
          apply_scopes_if_available chain.public_send(method_for_association_chain)
        else
          apply_scopes_if_available resource_class
        end
      end

      # Returns the method used to build a new resource from
      # #end_of_association_chain.
      def method_for_build
        (begin_of_association_chain || parent?) ? :build : :new
      end

      private

      # Applies has_scope scopes when the controller uses has_scope.
      def apply_scopes_if_available(target)
        respond_to?(:apply_scopes, true) ? apply_scopes(target) : target
      end
    end
  end
end
