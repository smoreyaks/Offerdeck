module Domain
  # One signed-in device. The session cookie carries only its id.
  Session = Data.define(:id, :user_id, :ip_address, :user_agent, :created_at)

  class Session
    # Sessions end 7 days after sign-in (Login plan: session expiry, 1 week),
    # whatever the cookie says, so a copied cookie doesn't stay valid.
    LIFETIME = 7 * 24 * 60 * 60

    def initialize(user_id:, id: nil, ip_address: nil, user_agent: nil, created_at: nil)
      super
    end

    def expired?(now)
      created_at.nil? || now - created_at > LIFETIME
    end
  end
end
