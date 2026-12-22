module ActiveAdmin
  module Generators
    class PageGenerator < Rails::Generators::NamedBase
      source_root File.expand_path('../templates', __FILE__)

      def generate_config_file
        template "page.rb.erb", "app/admin/#{page_path}.rb"
      end

      def generate_controller
        @controller_name = "#{page_path.camelize}Controller"
        template "controller.rb.erb", "app/controllers/admin/#{page_path}_controller.rb"
      end

      def generate_content_partial
        copy_file "_content.html.arb", "app/views/admin/#{page_path}/_content.html.arb"
      end

      private

      def page_path
        file_path.tr('/', '_')
      end

    end
  end
end
