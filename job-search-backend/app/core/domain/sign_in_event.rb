module Domain
  # One line of the sign-in log shown on the admin page.
  # outcome: "success", "failure" or "locked".
  SignInEvent = Data.define(:id, :user_id, :email_address, :outcome, :ip_address, :user_agent, :created_at)

  class SignInEvent
    def initialize(email_address:, outcome:, id: nil, user_id: nil, ip_address: nil, user_agent: nil, created_at: nil)
      super
    end
  end
end
