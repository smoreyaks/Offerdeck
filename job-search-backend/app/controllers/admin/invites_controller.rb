module Admin
  class InvitesController < BaseController
    # GET /admin/invites
    def index
      now = Time.current
      render json: Container.list_invites.call.map { |invite| invite_json(invite, now) }
    end

    # POST /admin/invites  { note: }  The response is the only time the invite
    # link is shown: only its digest is stored.
    def create
      result = Container.create_invite.call(created_by_user_id: current_user.id, note: params[:note])
      render json: {
        invite: invite_json(result[:invite], Time.current),
        invite_url: "#{frontend_origin}/signup?#{URI.encode_www_form(invite: result[:token])}"
      }, status: :created
    end

    private

    def invite_json(invite, now)
      invite.to_h.merge(status: invite.status(now))
    end

    def frontend_origin = ENV.fetch("ANGULAR_ORIGIN", "http://localhost:4200").chomp("/")
  end
end
