class SignupsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, store: RATE_LIMIT_STORE, with: -> { render_too_many_attempts }

  # POST /signup  { token:, email_address:, password: }  Invite-only: token is
  # the one-time code from the invite link. Signs the new account in.
  def create
    session = Container.sign_up.call(
      token: params.require(:token),
      email_address: params.require(:email_address),
      password: params.require(:password),
      ip_address: request.remote_ip,
      user_agent: request.user_agent
    )
    start_session(session, Container.users_repository.find(session.user_id))
    render json: session_payload, status: :created
  end
end
