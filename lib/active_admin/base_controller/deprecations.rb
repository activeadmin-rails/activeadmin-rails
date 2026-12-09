module ActiveAdmin
  class BaseController < ::InheritedResources::Base

    # Class methods that will not be available in a future version.
    module Deprecations
      DEPRECATED_CLASS_METHODS = {
        custom_actions:         'use `member_action` or `collection_action`',
        nested_belongs_to:      'use `belongs_to` in the resource registration',
        optional_belongs_to:    'use `belongs_to optional: true` in the resource registration',
        polymorphic_belongs_to: nil,
        singleton_belongs_to:   nil,
        with_role:              nil,
        without_protection:     nil
      }.freeze

      DEPRECATED_CLASS_METHODS.each do |name, advice|
        define_method name do |*args, **options, &block|
          message = "`#{name}` is deprecated and will be removed in a future version"
          message += "; #{advice}" if advice
          Deprecation.warn message
          super(*args, **options, &block)
        end
      end

      def has_scope(*args, **options, &block)
        Deprecation.warn "A future version will not apply `has_scope` scopes to the collection; " \
                         "call `apply_scopes` in `scoped_collection` instead"
        super
      end
    end
  end
end
