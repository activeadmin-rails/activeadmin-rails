require 'rails/generators/active_record'

module ActiveAdmin
  module Generators
    class InstallGenerator < ActiveRecord::Generators::Base
      desc "Installs Active Admin and generates the necessary migrations"
      argument :name, type: :string, default: "AdminUser"

      hook_for :users, default: "devise", desc: "Admin user generator to run. Skip with --skip-users"

      source_root File.expand_path("../templates", __FILE__)

      def copy_initializer
        @underscored_user_name = name.underscore.gsub('/', '_')
        @use_authentication_method = options[:users].present?
        template 'active_admin.rb.erb', 'config/initializers/active_admin.rb'
      end

      def setup_directory
        empty_directory "app/admin"
        copy_file 'dashboard/dashboard.rb', 'app/admin/dashboard.rb'
        copy_file 'dashboard/dashboard_controller.rb', 'app/controllers/admin/dashboard_controller.rb'
        copy_file 'dashboard/_content.html.arb', 'app/views/admin/dashboard/_content.html.arb'
        if options[:users].present?
          @user_class = name
          users = name.underscore.tr('/', '_').pluralize
          @user_controller_name = "#{users.camelize}Controller"
          template 'admin_users/admin.rb.erb', "app/admin/#{users}.rb"
          template 'admin_users/controller.rb.erb', "app/controllers/admin/#{users}_controller.rb"
          copy_file 'admin_users/_index_as_table.html.arb', "app/views/admin/#{users}/_index_as_table.html.arb"
          copy_file 'admin_users/_form.html.arb', "app/views/admin/#{users}/_form.html.arb"
        end
      end

      def setup_routes
        if options[:users] # Ensure Active Admin routes occur after Devise routes so that Devise has higher priority
          inject_into_file "config/routes.rb", "\n  ActiveAdmin.routes(self)", after: /devise_for .*, ActiveAdmin::Devise\.config/
        else
          route "ActiveAdmin.routes(self)"
        end
      end

      def create_assets
        generate "active_admin:assets"
      end

      def create_migrations
        migration_template 'migrations/create_active_admin_comments.rb.erb', 'db/migrate/create_active_admin_comments.rb'
      end
    end
  end
end
