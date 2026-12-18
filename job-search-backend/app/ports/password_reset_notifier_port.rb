module PasswordResetNotifierPort
  # Sends the password reset link for token to email_address.
  def send_reset(email_address:, token:)
    raise NotImplementedError, "#{self.class}#send_reset not implemented"
  end
end
