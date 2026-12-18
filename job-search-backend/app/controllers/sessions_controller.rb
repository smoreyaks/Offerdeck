class SessionsController < ApplicationController
  allow_unauthenticated_access only: :create
  rate_limit to: 10, within: 3.minutes, only: :create, store: RATE_LIMIT_STORE, with: -> { render_too_many_attempts }

  # GET /session  The signed-in account and its CSRF token; 401 when signed out.
  # Angular calls this on app load.
  def show
    render json: session_payload
  end

  # POST /session  { email_address:, password: }
  def create
    session = Container.sign_in.call(
      email_address: params.require(:email_address),
      password: params.require(:password),
      ip_address: request.remote_ip,
      user_agent: request.user_agent
    )
    start_session(session, Container.users_repository.find(session.user_id))
    render json: session_payload, status: :created
  end

  # DELETE /session  Signs this device out.
  def destroy
    end_session
    head :no_content
  end
end
