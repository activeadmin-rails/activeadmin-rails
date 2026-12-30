module ActiveAdmin
  module Comments

    # Actions for the comments resource controller registered in each namespace.
    module Controller
      extend ActiveSupport::Concern

      included do
        actions :index, :show, :create, :destroy

        # Store the author and namespace
        before_save do |comment|
          comment.namespace = active_admin_config.namespace.name
          comment.author    = current_active_admin_user
        end
      end

      # Prevent N+1 queries
      def scoped_collection
        super.includes(:author, :resource)
      end

      # Redirect to the resource show page after comment creation
      def create
        create! do |success, failure|
          success.html do
            redirect_back fallback_location: active_admin_root
          end
          failure.html do
            flash[:error] = I18n.t 'active_admin.comments.errors.empty_text'
            redirect_back fallback_location: active_admin_root
          end
        end
      end

      def destroy
        destroy! do |success, failure|
          success.html do
            if params[:return_to] == 'back'
              redirect_back fallback_location: active_admin_root
            else
              redirect_to action: :index
            end
          end
          failure.html do
            redirect_back fallback_location: active_admin_root
          end
        end
      end
    end

  end
end
