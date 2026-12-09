module ActiveAdmin
  # Responds to resource controller actions: sets a flash message, renders
  # invalid resources as unprocessable (422) and redirects with 303 See Other.
  class Responder < ActionController::Responder
    include Responders::FlashResponder

    self.error_status = 422
    self.redirect_status = :see_other
  end
end
