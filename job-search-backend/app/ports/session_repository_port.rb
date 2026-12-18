module SessionRepositoryPort
  # Creates a session for a user. Returns the Domain::Session.
  def create(user_id:, ip_address:, user_agent:)
    raise NotImplementedError, "#{self.class}#create not implemented"
  end

  # Returns the Domain::Session with this id, or nil.
  def find(id)
    raise NotImplementedError, "#{self.class}#find not implemented"
  end

  # Deletes one session (sign out, or an expired one).
  def delete(id)
    raise NotImplementedError, "#{self.class}#delete not implemented"
  end

  # Deletes every session a user has (one session per account; password reset).
  def delete_all_for_user(user_id)
    raise NotImplementedError, "#{self.class}#delete_all_for_user not implemented"
  end
end
