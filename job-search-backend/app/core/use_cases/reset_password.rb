module UseCases
  # Sets a new password from a reset link and signs the account out everywhere,
  # in case the old password was known to someone else. The token stops
  # working once the password changes. Returns the Domain::User.
  class ResetPassword
    BAD_TOKEN = "This reset link is invalid or has expired. Ask for a new one".freeze

    def initialize(users:, sessions:, unit_of_work:)
      @users = users
      @sessions = sessions
      @unit_of_work = unit_of_work
    end

    def call(token:, password:)
      user = token.present? && @users.find_by_password_reset_token(token)
      raise Errors::ValidationFailed, BAD_TOKEN unless user

      Domain::PasswordPolicy.validate!(password)

      @unit_of_work.transaction do
        @users.update_password(id: user.id, password: password)
        @sessions.delete_all_for_user(user.id)
      end
      user
    end
  end
end
