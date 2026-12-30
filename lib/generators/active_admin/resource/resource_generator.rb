require 'active_admin/generators/boilerplate'

module ActiveAdmin
  module Generators
    class ResourceGenerator < Rails::Generators::NamedBase
      desc "Registers resources with Active Admin"

      class_option :include_boilerplate, type: :boolean, default: false,
        desc: "Generate boilerplate code for your resource."

      source_root File.expand_path("../templates", __FILE__)

      def generate_config_file
        @boilerplate = ActiveAdmin::Generators::Boilerplate.new(class_name)
        template "admin.rb.erb", "app/admin/#{resources_path}.rb"
      end

      def generate_controller
        @controller_name = "#{resources_path.camelize}Controller"
        template "controller.rb.erb", "app/controllers/admin/#{resources_path}_controller.rb"
      end

      private

      def resources_path
        file_path.tr('/', '_').pluralize
      end

    end
  end
end
