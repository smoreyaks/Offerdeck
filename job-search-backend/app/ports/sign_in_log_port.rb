module SignInLogPort
  # Records one sign-in attempt. outcome: "success", "failure" or "locked".
  def record(email_address:, outcome:, user_id:, ip_address:, user_agent:)
    raise NotImplementedError, "#{self.class}#record not implemented"
  end

  # The most recent attempts, newest first (admin page).
  def recent(limit:)
    raise NotImplementedError, "#{self.class}#recent not implemented"
  end
end
