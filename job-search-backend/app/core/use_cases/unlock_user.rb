module UseCases
  # Admin page: clears the lock (and the failed-attempt count) on an account
  # locked after 10 failed sign-ins. The only way a lock is lifted.
  class UnlockUser
    def initialize(users:)
      @users = users
    end

    def call(id:) = @users.unlock(id: id)
  end
end
