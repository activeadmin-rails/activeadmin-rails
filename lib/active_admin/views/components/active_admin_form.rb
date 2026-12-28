module ActiveAdmin
  module Views
    class FormtasticProxy < ::Arbo::Rails::Forms::FormBuilderProxy
      def split_string_on(string, match)
        return "" unless string && match
        part_1 = string.split(Regexp.new("#{match}\\z")).first
        [part_1, match]
      end

      def opening_tag
        @opening_tag || ""
      end

      def closing_tag
        @closing_tag || ""
      end

      def render_in(context = arbo_context)
        pos = context.output_buffer.length
        context.output_buffer << opening_tag.html_safe
        children.map { |element| element.render_in(context) }
        context.output_buffer << closing_tag.html_safe
        context.output_buffer.to_str[pos..].html_safe
      end
    end

    class FieldsetProxy < FormtasticProxy
      private

      # Matches the markup of Formtastic's own fieldsets, including HTML in the legend.
      def build_fieldset(legend, attributes)
        legend_tag = helpers.content_tag(:legend, helpers.content_tag(:span, legend.to_s.html_safe)) if legend.present?

        @opening_tag = helpers.safe_join([helpers.tag(:fieldset, attributes, true), legend_tag, "<ol>".html_safe])
        @closing_tag = "</ol></fieldset>"
      end
    end

    class ActiveAdminForm < FormtasticProxy
      builder_method :active_admin_form_for

      def build(resource, options = {}, &block)
        @resource = resource
        options = options.deep_dup
        options[:builder] ||= ActiveAdmin::FormBuilder
        form_string = helpers.semantic_form_for(resource, options) do |f|
          @form_builder = f
          f.arbo_root = true if f.respond_to?(:arbo_root=)
        end

        @opening_tag, @closing_tag = split_string_on(form_string, "</form>")
        instance_eval(&block) if block_given?

        # Rails sets multipart automatically if a file field is present,
        # but the form tag has already been rendered before the block eval.
        if multipart? && @opening_tag !~ /multipart/
          @opening_tag.sub!(/<form/, '<form enctype="multipart/form-data"')
        end
      end

      def inputs(*args, &block)
        if block_given? && block.arity == 0
          wrapped_block = proc do
            wrap_it = form_builder.already_in_an_inputs_block ? true : false
            form_builder.already_in_an_inputs_block = true
            content = nil
            buffer = form_builder.template.with_output_buffer { content = block.call }
            content = buffer.to_s if buffer.present?
            form_builder.already_in_an_inputs_block = wrap_it
            content
          end
          insert_tag(SemanticInputsProxy, form_builder, *args, &wrapped_block)
        else
          # Set except option to prevent sensitive fields from being shown in forms by default.
          # ActiveAdmin::FormBuilder does this too, but a custom :builder might not.
          opts = args.extract_options!
          except = Array.wrap(opts[:except]) + ActiveAdmin.application.filter_attributes

          proxy_call_to_form(:inputs, *args, opts.merge(except: except), &block)
        end
      end

      def input(*args)
        proxy_call_to_form :input, *args
      end

      def actions(*args, &block)
        block_given? ?
          insert_tag(SemanticActionsProxy, form_builder, *args, &block) :
          actions(*args) { commit_action_with_cancel_link }
      end

      def commit_action_with_cancel_link
        add_create_another_checkbox
        action(:submit)
        cancel_link
      end

      def add_create_another_checkbox
        if %w(new create).include?(helpers.action_name) && helpers.try(:active_admin_config).try(:create_another)
          current_arbo_element.add_child(create_another_checkbox)
        end
      end

      def has_many(*args, &block)
        insert_tag(HasManyProxy, form_builder, *args, &block)
      end

      def multipart?
        form_builder && form_builder.multipart?
      end

      def object
        form_builder.object
      end

      def form_buffers
        raise "'form_buffers' has been removed from ActiveAdmin::FormBuilder, please read https://github.com/varyonic/activeadmin/blob/main/docs/5-forms.md for details."
      end

      private

      def create_another_checkbox
        create_another = params[:create_another]
        label = @resource.class.model_name.human
        Arbo::Context.new do
          li class: 'create_another' do
            input(
              checked: create_another,
              id: 'create_another',
              name: 'create_another',
              type: 'checkbox'
            )
            label(I18n.t('active_admin.create_another', model: label), for: 'create_another')
          end
        end
      end
    end

    class SemanticInputsProxy < FieldsetProxy
      def build(form_builder, *args)
        html_options = args.extract_options!.except(:except)
        html_options[:class] ||= "inputs"
        legend = html_options.delete(:name) || html_options.delete(:title) || args.first
        if legend.is_a?(::Symbol)
          legend = form_builder.send(:localized_string, legend, legend, :title).presence || legend
        end

        build_fieldset(legend, html_options)
        super(html_options)
      end
    end

    class SemanticActionsProxy < FieldsetProxy
      def build(form_builder, *args)
        html_options = args.extract_options!.dup
        html_options[:class] ||= "actions"

        build_fieldset(html_options.delete(:name), html_options)
        super(html_options)
      end
    end

    class HasManyProxy < FormtasticProxy
      def build(form_builder, *args, &block)
        text_node form_builder.has_many(*args, &block)
      end
    end
  end
end
