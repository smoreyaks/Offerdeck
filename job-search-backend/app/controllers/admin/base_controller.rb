module Admin
  # The hidden admin page's API (Login plan: single admin page). Every route
  # checks the admin flag first. Anyone else gets a 404, as if the page
  # didn't exist. The flag is set directly in the database
  # (bin/rails offerdeck:make_admin), never through the app.
  class BaseController < ApplicationController
    before_action :require_admin

    private

    def require_admin
      render json: { error: "Not found" }, status: :not_found unless current_user&.admin?
    end
  end
end
