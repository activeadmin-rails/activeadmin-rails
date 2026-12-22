module ActiveAdmin
  class ResourceController < BaseController

    # The index, show, new, edit, create, update and destroy actions.
    #
    # Each action is also available with a bang, e.g. `create!`, for calling
    # from an action that overrides it. Actions that save or destroy accept a
    # block to customize the response, for the success and failure cases
    # separately:
    #
    #   def create
    #     create! do |success, failure|
    #       success.html { redirect_to collection_path }
    #       failure.html { render :new }
    #     end
    #   end
    #
    # A block taking one argument receives the responder for either case; a
    # block taking none returns the location to redirect to.
    module Actions
      extend ActiveSupport::Concern

      included do
        self.responder = ActiveAdmin::Responder
      end

      # GET /resources
      def index(options = {}, &block)
        respond_with(*with_chain(collection), options, &block)
      end
      alias index! index

      # GET /resources/1
      def show(options = {}, &block)
        respond_with(*with_chain(resource), options, &block)
      end
      alias show! show

      # GET /resources/new
      def new(options = {}, &block)
        respond_with(*with_chain(build_resource), options, &block)
      end
      alias new! new

      # GET /resources/1/edit
      def edit(options = {}, &block)
        respond_with(*with_chain(resource), options, &block)
      end
      alias edit! edit

      # POST /resources
      def create(options = {}, &block)
        object = build_resource
        options[:location] ||= smart_resource_url if create_resource(object)
        respond_with_dual_blocks(object, options, &block)
      end
      alias create! create

      # PUT /resources/1
      def update(options = {}, &block)
        object = resource
        options[:location] ||= smart_resource_url if update_resource(object, resource_params)
        respond_with_dual_blocks(object, options, &block)
      end
      alias update! update

      # DELETE /resources/1
      def destroy(options = {}, &block)
        object = resource
        options[:location] ||= smart_collection_url
        destroy_resource(object)
        respond_with_dual_blocks(object, options, &block)
      end
      alias destroy! destroy

      protected :index!, :show!, :new!, :edit!, :create!, :update!, :destroy!

      # Discards every message sent to it: stands in for the responder of
      # the case (success or failure) that did not happen.
      class BlankSlate < BasicObject
        def method_missing(*)
          nil
        end

        def respond_to_missing?(*)
          true
        end
      end

      private

      # Adds the given object to the association chain, for respond_with.
      def with_chain(object)
        association_chain + [object]
      end

      def respond_with_dual_blocks(object, options, &block)
        args = with_chain(object) << options

        case block&.arity
        when 2
          respond_with(*args) do |responder|
            if object.errors.empty?
              block.call(responder, BlankSlate.new)
            else
              block.call(BlankSlate.new, responder)
            end
          end
        when 1
          respond_with(*args, &block)
        else
          options[:location] = block.call if block
          respond_with(*args)
        end
      end
    end
  end
end
