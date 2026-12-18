module Admin
  class SignInEventsController < BaseController
    # GET /admin/sign_in_events  The latest 100 sign-in attempts.
    def index
      render_collection(Container.list_sign_in_events.call)
    end
  end
end
