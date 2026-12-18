module UserRepositoryPort
  # Returns the Domain::User with this id. Raises Errors::NotFound if none.
  def find(id)
    raise NotImplementedError, "#{self.class}#find not implemented"
  end

  # Returns the Domain::User for an email address (any case), or nil.
  def find_by_email(email_address)
    raise NotImplementedError, "#{self.class}#find_by_email not implemented"
  end

  # Returns every account, oldest first (admin page).
  def all
    raise NotImplementedError, "#{self.class}#all not implemented"
  end

  # Looks up the account for an email and checks the password against it.
  # Returns { user: Domain::User or nil, password_ok: Boolean }. Takes about
  # the same time whether or not the email exists, so response times don't
  # reveal which addresses have accounts.
  def check_credentials(email_address:, password:)
    raise NotImplementedError, "#{self.class}#check_credentials not implemented"
  end

  # Creates an account. Raises Errors::ValidationFailed for a taken or invalid
  # email. Returns the Domain::User.
  def create(email_address:, password:)
    raise NotImplementedError, "#{self.class}#create not implemented"
  end

  # Adds one failed attempt and locks the account once it reaches lock_after,
  # in one atomic update. Returns the updated Domain::User.
  def record_failed_login(id:, lock_after:)
    raise NotImplementedError, "#{self.class}#record_failed_login not implemented"
  end

  # Clears the failed-attempt count after a successful sign-in.
  def reset_failed_logins(id:)
    raise NotImplementedError, "#{self.class}#reset_failed_logins not implemented"
  end

  # Clears the lock and the failed-attempt count (admin page). Returns the user.
  def unlock(id:)
    raise NotImplementedError, "#{self.class}#unlock not implemented"
  end

  # A short-lived token for a password reset link. It stops working once used
  # (the password changes) or after it expires.
  def password_reset_token(id:)
    raise NotImplementedError, "#{self.class}#password_reset_token not implemented"
  end

  # The Domain::User a reset token belongs to, or nil if it's invalid or expired.
  def find_by_password_reset_token(token)
    raise NotImplementedError, "#{self.class}#find_by_password_reset_token not implemented"
  end

  # Sets a new password. Returns the Domain::User.
  def update_password(id:, password:)
    raise NotImplementedError, "#{self.class}#update_password not implemented"
  end
end
