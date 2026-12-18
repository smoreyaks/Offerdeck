module Domain
  # Plain-Ruby account entity. Never carries the password or its digest.
  User = Data.define(:id, :email_address, :admin, :failed_login_attempts, :locked_at, :created_at) do
    def initialize(email_address:, id: nil, admin: false, failed_login_attempts: 0, locked_at: nil, created_at: nil)
      super
    end

    def admin? = admin == true
    def locked? = !locked_at.nil?
  end
end
