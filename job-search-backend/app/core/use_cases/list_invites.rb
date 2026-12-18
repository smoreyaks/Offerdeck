module UseCases
  # Admin page: every invite, newest first.
  class ListInvites
    def initialize(invites:)
      @invites = invites
    end

    def call = @invites.all
  end
end
