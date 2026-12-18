module InviteRepositoryPort
  # Stores a new invite by its token digest. Returns the Domain::Invite.
  def create(token_digest:, expires_at:, note:, created_by_user_id:)
    raise NotImplementedError, "#{self.class}#create not implemented"
  end

  # The Domain::Invite with this token digest, or nil.
  def find_by_digest(token_digest)
    raise NotImplementedError, "#{self.class}#find_by_digest not implemented"
  end

  # Marks an invite used by user_id, only if it's still unused, in one atomic
  # update. Returns true if this call used it, false if it was already used.
  def mark_used(id:, user_id:)
    raise NotImplementedError, "#{self.class}#mark_used not implemented"
  end

  # Every invite, newest first (admin page).
  def all
    raise NotImplementedError, "#{self.class}#all not implemented"
  end
end
