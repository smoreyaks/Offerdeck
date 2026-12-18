module UseCases
  # Ends one session. Deleting the row (not just the cookie) means a copied
  # cookie stops working too.
  class SignOut
    def initialize(sessions:)
      @sessions = sessions
    end

    def call(session_id:)
      @sessions.delete(session_id) if session_id.present?
      nil
    end
  end
end
