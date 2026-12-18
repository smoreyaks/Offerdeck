module UseCases
  # Signs an account in and returns its new Domain::Session (Login plan, 9 Dec).
  #
  # - Wrong email or password: Errors::Unauthenticated, with one message for
  #   both, so it never reveals which addresses have accounts.
  # - The 10th failed attempt locks the account until the admin unlocks it.
  # - A locked account is told it's locked only when the password is right, so
  #   the lock itself doesn't confirm an address to someone guessing.
  # - One active session per account: a successful sign-in deletes the
  #   account's older sessions, so the earlier device is signed out.
  # Every attempt is written to the sign-in log.
  class SignIn
    INVALID = "Email or password is incorrect".freeze
    LOCKED = "This account is locked after too many failed sign-ins. Ask the admin to unlock it".freeze

    def initialize(users:, sessions:, sign_in_log:, unit_of_work:)
      @users = users
      @sessions = sessions
      @sign_in_log = sign_in_log
      @unit_of_work = unit_of_work
    end

    def call(email_address:, password:, ip_address: nil, user_agent: nil)
      @request = { email_address: email_address.to_s, ip_address: ip_address, user_agent: user_agent }
      result = @users.check_credentials(email_address: email_address, password: password)
      user = result[:user]

      fail_with(nil, "failure", Errors::Unauthenticated, INVALID) if user.nil?
      if user.locked?
        error = result[:password_ok] ? [Errors::AccountLocked, LOCKED] : [Errors::Unauthenticated, INVALID]
        fail_with(user.id, "locked", *error)
      end
      unless result[:password_ok]
        updated = @users.record_failed_login(id: user.id, lock_after: Domain::LockoutPolicy::MAX_FAILED_ATTEMPTS)
        fail_with(user.id, updated.locked? ? "locked" : "failure", Errors::Unauthenticated, INVALID)
      end

      session = @unit_of_work.transaction do
        @users.reset_failed_logins(id: user.id)
        @sessions.delete_all_for_user(user.id)
        @sessions.create(user_id: user.id, ip_address: ip_address, user_agent: user_agent)
      end
      log(user.id, "success")
      session
    end

    private

    def fail_with(user_id, outcome, error_class, message)
      log(user_id, outcome)
      raise error_class, message
    end

    def log(user_id, outcome)
      @sign_in_log.record(**@request, outcome: outcome, user_id: user_id)
    end
  end
end
