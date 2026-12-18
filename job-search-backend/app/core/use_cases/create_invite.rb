module UseCases
  # Admin page: creates a one-time invite that expires in 2 weeks. Returns
  # { invite:, token: }. The token is the only copy; only its digest is stored,
  # so the link can be shown once, now.
  class CreateInvite
    def initialize(invites:, clock: -> { Time.current })
      @invites = invites
      @clock = clock
    end

    def call(created_by_user_id:, note: nil)
      token = Domain::Invite.generate_token
      invite = @invites.create(
        token_digest: Domain::Invite.digest(token),
        expires_at: @clock.call + Domain::Invite::LIFETIME,
        note: note.to_s.strip.first(200),
        created_by_user_id: created_by_user_id
      )
      { invite: invite, token: token }
    end
  end
end
