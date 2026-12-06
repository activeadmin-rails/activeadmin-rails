# Upgrading

## Inherited Resources removed

Active Admin's controllers no longer depend on the
[inherited_resources](https://github.com/activeadmin/inherited_resources) gem,
or on [has_scope](https://github.com/heartcombo/has_scope), which it brought in.
Releases that still depend on Inherited Resources warn about most of the
changes below, so fix any deprecation warnings first.

### Dependencies

* Add `inherited_resources` or `has_scope` to your Gemfile if your application
  uses them outside Active Admin.
* `ActiveAdmin::BaseController` inherits from `ApplicationController` rather
  than `InheritedResources::Base`, so the `InheritedResources.parent_controller`
  setting no longer applies.
* Inherited Resources replaced Rails' scaffold controller generator. If you set
  `config.app_generators.scaffold_controller = :scaffold_controller` to undo
  that, you can remove it.

### Controllers

* `defaults finder: :find_by_name!` is replaced by `config.finder = :find_by_name!`
  in the resource registration. `defaults` is no longer available.
* `custom_actions` is replaced by `member_action` and `collection_action`.
* `optional_belongs_to` is replaced by `belongs_to optional: true` in the
  resource registration.
* `nested_belongs_to`, `polymorphic_belongs_to`, `singleton_belongs_to`,
  `with_role` and `without_protection` are no longer available.
* `has_scope` scopes are no longer applied to the collection automatically.
  Apply them yourself:

  ```ruby
  controller do
    has_scope :featured, type: :boolean

    def scoped_collection
      apply_scopes(super)
    end
  end
  ```

### belongs_to

* `belongs_to` accepts the `:optional`, `:class_name`, `:param` and `:finder`
  options, and raises `ArgumentError` for any other.
* `:param` is deprecated: nested routes always use the parent resource's id
  param.
* `parent_path` and `parent_url` return nil when there is no parent, rather than
  raising.

### Other changes

* A controller's `resource_class` instance method is protected. It remains
  available to views.
