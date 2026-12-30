---
layout: default
nav_order: 9
title: Batch Actions
redirect_from: /docs/9-batch-actions.html
---

# Batch Actions

By default, the index page provides you a "Batch Action" to quickly delete records,
as well as an API for you to easily create your own. Note that if you override the
default index, you must add `selectable_column` back for batch actions to be usable:

```ruby
# app/views/admin/posts/_index_as_table.html.arb
index_table_for(collection, default_table_options) do
  selectable_column
  # ...
end
```

## Creating your own

Use `config.add_batch_action` to declare your own, giving it a name and a
title, eg:

```ruby
ActiveAdmin.configure_resource Post do |config|
  config.add_batch_action :flag, "Flag"
end
```

and define a `batch_action_<name>` method in the controller:

```ruby
class Admin::PostsController < ActiveAdmin::ResourceController
  protected
  def batch_action_flag(ids, inputs)
    batch_action_collection.find(ids).each do |post|
      post.flag! :hot
    end
    redirect_to collection_path, alert: "The posts have been flagged."
  end
end
```

The controller method
is passed an array of the record IDs that the user selected, so you can perform
your desired batch action on all of them.

### Disabling Batch Actions

You can disable batch actions at the application, namespace, or resource level:

```ruby
# config/initializers/active_admin.rb
ActiveAdmin.setup do |config|

  # Application level:
  config.batch_actions = false

  # Namespace level:
  config.namespace :admin do |admin|
    admin.batch_actions = false
  end
end

# app/admin/posts.rb
ActiveAdmin.configure_resource Post do |config|

  # Resource level:
  config.batch_actions = false
end
```

### Modification

If you want, you can override the default batch action to do whatever you want:

```ruby
class Admin::PostsController < ActiveAdmin::ResourceController
  protected
  def batch_action_destroy(ids, inputs)
    redirect_to collection_path, alert: "Didn't really delete these!"
  end
end
```

### Removal

You can remove a batch action by name:

```ruby
ActiveAdmin.configure_resource Post do |config|
  config.remove_batch_action :destroy
end
```

### Conditional display

You can control whether or not the batch action is available via the `:if`
option, which is executed in the view context.

```ruby
ActiveAdmin.configure_resource Post do |config|
  config.add_batch_action :flag, "Flag", if: proc{ can? :flag, Post }
end
```

### Priority in the drop-down menu

You can change the order of batch actions through the `:priority` option:

```ruby
ActiveAdmin.configure_resource Post do |config|
  config.add_batch_action :flag, "Flag", priority: 1
end
```

### Confirmation prompt

You can pass a custom string to prompt the user with:

```ruby
ActiveAdmin.configure_resource Post do |config|
  config.add_batch_action :flag, "Flag", confirm: "Are you sure??"
end
```

### Batch Action forms

If you want to capture input from the user as they perform a batch action,
Active Admin has just the thing for you:

```ruby
config.add_batch_action :flag, "Flag", form: {
  type: %w[Offensive Spam Other],
  reason: :text,
  notes:  :textarea,
  hide:   :checkbox,
  date:   :datepicker
}

class Admin::PostsController < ActiveAdmin::ResourceController
  protected
  def batch_action_flag(ids, inputs)
    # inputs is a hash of all the form fields you requested
    redirect_to collection_path, notice: [ids, inputs].to_s
  end
end
```

If you pass a nested array, it will behave just like Formtastic would, with the first
element being the text displayed and the second element being the value.

```ruby
config.add_batch_action :doit, "Do it", form: {user: [['Jake',2], ['Mary',3]]}
```

When you have dynamic form inputs you can pass a proc instead:

```ruby
config.add_batch_action :doit, "Do it", form: -> { {user: User.pluck(:name, :id)} }
```

Under the covers this is powered by the JS `ActiveAdmin.ModalDialog` which you
can use yourself:

```coffee
if $('body.admin_users').length
  $('a[data-prompt]').click ->
    ActiveAdmin.ModalDialog $(@).data('prompt'), comment: 'textarea',
      (inputs)=>
        $.post "/admin/users/#{$(@).data 'id'}/change_state",
          comment: inputs.comment, state: $(@).data('state'),
          success: ->
            window.location.reload()
```

### Translation

By default, the name of the batch action will be used to lookup a label for the
menu. It will lookup in `active_admin.batch_actions.labels.#{your_batch_action}`.

So this:

```ruby
ActiveAdmin.configure_resource Post do |config|
  config.add_batch_action :publish, "Publish"
end
```

Can be translated with:

```yaml
# config/locales/en.yml
en:
  active_admin:
    batch_actions:
      labels:
        publish: "Publish"
```

### Support for other index types

You can easily use `batch_action` in the other index views, *Grid*, *Block*,
and *Blog*; however, these will require custom styling to fit your needs.

```ruby
ActiveAdmin.configure_resource Post do |config|

  # By default, the "Delete" batch action is provided

  # Index as Grid
  config.set_page_presenter :index, ActiveAdmin::PagePresenter.new(as: :grid) { |post|
    resource_selection_cell post
    h2 auto_link post
  }

  # Index as Blog requires nothing special

  # Index as Block
  config.set_page_presenter :index, ActiveAdmin::PagePresenter.new(as: :block) { |post|
    div for: post do
      resource_selection_cell post
    end
  }

end
```

### BTW

In order to perform the batch action, the entire *Table*, *Grid*, etc. is
wrapped in a form that submits the IDs of the selected rows to your batch_action.

Since nested `<form>` tags in HTML often results in unexpected behavior, you
may need to modify the custom behavior you've built using to prevent conflicts.

Specifically, if you are using HTTP methods like `PUT` or `PATCH` with a custom
form on your index page this may result in your batch action being `PUT`ed
instead of `POST`ed which will create a routing error. You can get around this
by either moving the nested form to another page or using a POST so it doesn't
override the batch action. As well, behavior may vary by browser.
