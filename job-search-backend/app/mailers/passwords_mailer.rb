# The password reset email (Login plan: password reset by email). The link
# opens the Angular reset page; the token in it expires after 15 minutes and
# stops working once the password changes.
class PasswordsMailer < ApplicationMailer
  def reset(email_address, reset_url)
    @reset_url = reset_url
    mail to: email_address, subject: "Reset your Offerdeck password"
  end
end
