module UseCases
  # Admin page: every account, with its lock status.
  class ListUsers
    def initialize(users:)
      @users = users
    end

    def call = @users.all
  end
end
