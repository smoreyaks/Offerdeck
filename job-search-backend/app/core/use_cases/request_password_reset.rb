module UseCases
  # Sends a password reset email if the address has an account. Always returns
  # nil and never says whether it found one, so the form can't be used to find
  # out who has an account. A reset doesn't unlock a locked account; only the
  # admin can (Login plan, 10 Dec).
  class RequestPasswordReset
    def initialize(users:, notifier:)
      @users = users
      @notifier = notifier
    end

    def call(email_address:)
      user = @users.find_by_email(email_address)
      return nil if user.nil?

      @notifier.send_reset(email_address: user.email_address, token: @users.password_reset_token(id: user.id))
      nil
    end
  end
end
