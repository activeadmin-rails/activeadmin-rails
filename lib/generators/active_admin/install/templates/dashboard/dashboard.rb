ActiveAdmin.configure_page "Dashboard", namespace: :admin do |config|
  config.menu_item_options = { priority: 1, label: proc { I18n.t("active_admin.dashboard") } }
  config.set_page_options :index, title: proc { I18n.t("active_admin.dashboard") }
end
