class PasswordsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 5, within: 3.minutes, store: RATE_LIMIT_STORE, with: -> { render_too_many_attempts }

  # POST /passwords  { email_address: }  Emails a reset link if the address
  # has an account. Always answers the same way, so it can't be used to find
  # out who has one.
  def create
    Container.request_password_reset.call(email_address: params.require(:email_address))
    render json: { message: "If that address has an account, a reset link is on its way" }, status: :accepted
  end

  # PATCH /passwords  { token:, password: }  The token comes from the reset
  # link. The token is sent in the body, not the URL, so it stays out of logs.
  def update
    Container.reset_password.call(token: params.require(:token), password: params.require(:password))
    render json: { message: "Your password has been changed. Sign in with your new password" }
  end
end
