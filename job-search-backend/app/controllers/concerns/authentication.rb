# Cookie sessions for the API (Login plan step 1, adapted from the Rails 8
# authentication generator for API mode).
#
# - The session cookie is signed and HTTP-only, holds only the session row's
#   id, is SameSite=Lax, secure in production, and lasts 7 days. The server
#   also rejects sessions older than 7 days (UseCases::ResolveSession).
# - Every action needs a valid session unless the controller opts out with
#   allow_unauthenticated_access; without one it answers 401 (step 3).
# - CSRF: every signed-in write must send X-CSRF-Token. The token is an HMAC
#   of the session, handed to Angular in the JSON of GET /session and sign-in.
#   Another site can't read that response (CORS), so it can't forge a write.
# - The few writes that work without a session (sign in, sign up, password
#   reset) must be JSON. A plain HTML form can't send JSON across sites
#   without a CORS preflight, which only the Angular origin passes.
module Authentication
  extend ActiveSupport::Concern

  SESSION_COOKIE = :offerdeck_session
  CSRF_HEADER = "X-CSRF-Token".freeze

  included do
    include ActionController::Cookies

    before_action :require_authentication
    before_action :verify_csrf_token
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
      skip_before_action :verify_csrf_token, **options
      before_action :require_json_request, **options
    end
  end

  private

  attr_reader :current_user, :current_session

  def require_authentication
    return if resume_session

    render json: { error: "Please sign in to continue" }, status: :unauthorized
  end

  def resume_session
    result = Container.resolve_session.call(session_id: cookies.signed[SESSION_COOKIE])
    return false if result.nil?

    @current_session = result[:session]
    @current_user = result[:user]
  end

  def start_session(session, user)
    cookies.signed[SESSION_COOKIE] = {
      value: session.id,
      httponly: true,
      secure: Rails.env.production?,
      same_site: :lax,
      expires: Domain::Session::LIFETIME.seconds.from_now
    }
    @current_session = session
    @current_user = user
  end

  def end_session
    Container.sign_out.call(session_id: current_session&.id || cookies.signed[SESSION_COOKIE])
    cookies.delete(SESSION_COOKIE)
    @current_session = nil
    @current_user = nil
  end

  # What GET /session, sign-in and sign-up answer with.
  def session_payload
    {
      user: { id: current_user.id, email_address: current_user.email_address, admin: current_user.admin? },
      csrf_token: csrf_token_for(current_session)
    }
  end

  def verify_csrf_token
    return if request.get? || request.head?
    return if ActiveSupport::SecurityUtils.secure_compare(request.headers[CSRF_HEADER].to_s, csrf_token_for(current_session))

    render json: { error: "Your session's security token is missing or out of date. Reload the page and try again" },
           status: :forbidden
  end

  def csrf_token_for(session)
    OpenSSL::HMAC.hexdigest("SHA256", csrf_secret, "#{session.id}:#{session.created_at.to_i}")
  end

  def csrf_secret
    Rails.application.key_generator.generate_key("offerdeck csrf token", 32)
  end

  def require_json_request
    return if request.get? || request.head? || request.media_type == "application/json"

    render json: { error: "Send this request as JSON" }, status: :unsupported_media_type
  end

  # Per-IP limit for the routes that don't need a session (sign in, sign up,
  # password reset), on top of the per-account lockout (Login plan step 6).
  def render_too_many_attempts
    render json: { error: "Too many attempts from this network. Wait a few minutes and try again" },
           status: :too_many_requests
  end
end
