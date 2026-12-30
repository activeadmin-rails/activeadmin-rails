require 'rails_helper'

RSpec.describe "AA installation" do
  context "should create" do

    it "active_admin.scss" do
      path = Rails.root + "app/assets/stylesheets/active_admin.scss"

      expect(File.exist?(path)).to eq true
    end

    it "active_admin.js" do
      path = Rails.root + "app/assets/javascripts/active_admin.js"

      expect(File.exist?(path)).to eq true
    end

    it "the dashboard" do
      path = Rails.root + "app/admin/dashboard.rb"

      expect(File.exist?(path)).to eq true
    end

    %w(
      app/controllers/admin/dashboard_controller.rb
      app/views/admin/dashboard/_content.html.arb
      app/admin/admin_users.rb
      app/controllers/admin/admin_users_controller.rb
      app/views/admin/admin_users/_index_as_table.html.arb
      app/views/admin/admin_users/_form.html.arb
    ).each do |file|
      it file do
        expect(File.exist?(Rails.root + file)).to eq true
      end
    end

    it "the initializer" do
      path = Rails.root + "config/initializers/active_admin.rb"

      expect(File.exist?(path)).to eq true
    end

  end
end
