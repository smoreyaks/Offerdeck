module UseCases
  # Admin page: the most recent sign-in attempts, so odd activity can be spotted.
  class ListSignInEvents
    DEFAULT_LIMIT = 100

    def initialize(sign_in_log:)
      @sign_in_log = sign_in_log
    end

    def call(limit: DEFAULT_LIMIT) = @sign_in_log.recent(limit: limit)
  end
end
