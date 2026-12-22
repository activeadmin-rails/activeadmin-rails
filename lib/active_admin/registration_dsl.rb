# The registration DSL evaluates the blocks given to ActiveAdmin.register and
# ActiveAdmin.register_page. Everything it needs from core is wired up here,
# ready for extraction into the activeadmin-dsl gem.
require 'active_admin/dsl'
require 'active_admin/resource_dsl'
require 'active_admin/page_dsl'
require 'active_admin/filters/dsl'

module ActiveAdmin
  module RegistrationDSL

    module NamespaceExtension
      protected

      def unload_resources!
        # Remove circular references
        resources.each do |resource|
          resource.dsl.run_registration_block { @config = nil } if resource.is_a?(Resource) && resource.dsl
        end
        super
      end

      def parse_registration_block(config, &block)
        config.dsl = ResourceDSL.new(config)
        config.dsl.run_registration_block(&block)
      end

      def parse_page_registration_block(config, &block)
        PageDSL.new(config).run_registration_block(&block)
      end
    end

    module ResourceExtension
      # Store a reference to the DSL so that we can dereference it during garbage collection.
      attr_accessor :dsl
    end

  end
end

ActiveAdmin::Namespace.prepend ActiveAdmin::RegistrationDSL::NamespaceExtension
ActiveAdmin::Resource.include  ActiveAdmin::RegistrationDSL::ResourceExtension
ActiveAdmin::ResourceDSL.include ActiveAdmin::Filters::DSL
