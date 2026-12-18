module UseCases
  # Invite-only sign-up (Login plan: one-time invite links). Creates the
  # account, uses up the invite and signs the new account in, all in one
  # transaction, so a failure leaves neither an account nor a used invite.
  # Returns the new Domain::Session.
  class SignUp
    BAD_INVITE = "This invite link is invalid, already used or expired. Ask the admin for a new one".freeze

    def initialize(invites:, users:, sessions:, sign_in_log:, unit_of_work:, clock: -> { Time.current })
      @invites = invites
      @users = users
      @sessions = sessions
      @sign_in_log = sign_in_log
      @unit_of_work = unit_of_work
      @clock = clock
    end

    def call(token:, email_address:, password:, ip_address: nil, user_agent: nil)
      invite = token.present? && @invites.find_by_digest(Domain::Invite.digest(token))
      raise Errors::ValidationFailed, BAD_INVITE if !invite || invite.used? || invite.expired?(@clock.call)

      Domain::PasswordPolicy.validate!(password)

      user, session = @unit_of_work.transaction do
        user = @users.create(email_address: email_address, password: password)
        # Checked again inside the transaction: of two sign-ups racing on one
        # link, only one gets to use it.
        raise Errors::ValidationFailed, BAD_INVITE unless @invites.mark_used(id: invite.id, user_id: user.id)

        [user, @sessions.create(user_id: user.id, ip_address: ip_address, user_agent: user_agent)]
      end

      @sign_in_log.record(email_address: user.email_address, outcome: "success", user_id: user.id,
                          ip_address: ip_address, user_agent: user_agent)
      session
    end
  end
end
