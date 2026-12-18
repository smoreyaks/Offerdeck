module UseCases
  # Turns the session id from the cookie into { session:, user: }, or nil when
  # there's no valid session. A session older than 7 days, or one whose
  # account has since been locked, is deleted and treated as signed out.
  class ResolveSession
    def initialize(sessions:, users:, clock: -> { Time.current })
      @sessions = sessions
      @users = users
      @clock = clock
    end

    def call(session_id:)
      return nil if session_id.blank?

      session = @sessions.find(session_id)
      return nil if session.nil?

      user = find_user(session.user_id)
      if user.nil? || user.locked? || session.expired?(@clock.call)
        @sessions.delete(session.id)
        return nil
      end

      { session: session, user: user }
    end

    private

    def find_user(id)
      @users.find(id)
    rescue Errors::NotFound
      nil
    end
  end
end
