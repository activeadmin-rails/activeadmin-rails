---
layout: default
nav_order: 15
title: Registration DSL
redirect_from: /docs/15-registration-dsl.html
---

# Registration DSL

Active Admin can be configured without a DSL: `ActiveAdmin.configure_resource`
and `ActiveAdmin.configure_page` yield the resource configuration, and you
write the controllers and views as plain Rails code. This is what the
generators produce, and what the rest of this documentation describes.

The registration DSL is an alternative. `ActiveAdmin.register` and
`ActiveAdmin.register_page` evaluate a block of DSL methods, and Active Admin
generates the controller for you:

```ruby
ActiveAdmin.register Post do
  permit_params :title, :body

  index do
    selectable_column
    column :title
    actions
  end

  filter :title
end
```

The DSL will move into a separate gem, `activeadmin-dsl`. For now it is
bundled with `activeadmin-rails`.

## Equivalents

Each DSL method has an equivalent without the DSL. `config` is the resource or
page configuration yielded by `configure_resource` or `configure_page`; the
controller is `app/controllers/admin/posts_controller.rb`; views go in
`app/views/admin/posts/`.

### Resources and pages

| DSL | Without the DSL |
| --- | --- |
| `config` | `config` |
| `controller do ... end` | Define methods in the controller class |
| `include MyModule` | Call your own method with `config` |
| `menu options` | `config.menu_item_options = options` |
| `navigation_menu :name` | `config.navigation_menu_name = :name` |
| `breadcrumb { ... }` | `config.breadcrumb = proc { ... }` |
| `action_item :name, options do ... end` | `config.add_action_item :name, options do ... end` |
| `sidebar :name, options do ... end` | `config.add_sidebar_section :name, options` and a `_name_sidebar` partial |
| `belongs_to :parent, options` | `config.belongs_to :parent, options` |

### Resources

| DSL | Without the DSL |
| --- | --- |
| `permit_params :a, :b` | Define `permitted_attr_names` in the controller |
| `actions :index, :show` | `actions :index, :show` in the controller |
| `index do ... end` | An `_index_as_table` partial |
| `index options` | `config.set_page_options :index, options` |
| `index as: :grid do ... end` | `config.set_page_presenter :index, ActiveAdmin::PagePresenter.new(as: :grid) { ... }` |
| `show do ... end` | A `_show` partial |
| `form do ... end` | A `_form` partial |
| `csv do ... end` | Define `csv_builder` in the controller |
| `filter :name, options` | `config.add_filter :name, options` |
| `remove_filter :name` | `config.remove_filter :name` |
| `preserve_default_filters!` | `config.preserve_default_filters!` |
| `scope :name, options` | `config.scope :name, options` |
| `scope_to :method` | `config.scope_to :method` |
| `includes :association` | Define `apply_includes` in the controller |
| `order_by(:column) { ... }` | `config.ordering[:column] = proc { ... }` |
| `decorate_with PostDecorator` | `config.decorator_class_name = "::PostDecorator"` |
| `batch_action :name, options` | `config.add_batch_action :name, "Title", options` and a `batch_action_name` controller method |
| `batch_action :name, false` | `config.remove_batch_action :name` |
| `member_action :name, options do ... end` | `config.add_member_route :name, options` and a controller action |
| `collection_action :name, options do ... end` | `config.add_collection_route :name, options` and a controller action |
| `before_save do ... end` (and other callbacks) | `before_save do ... end` in the controller |
| `before_action ...` (and other filters) | `before_action ...` in the controller |

### Pages

| DSL | Without the DSL |
| --- | --- |
| `content do ... end` | A `_content` partial |
| `content options` | `config.set_page_options :index, options` |
| `page_action :name, options do ... end` | `config.add_page_route :name, options` and a controller action |
