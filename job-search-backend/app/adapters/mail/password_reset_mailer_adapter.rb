# Implements PasswordResetNotifierPort with Action Mailer. The link points at
# the Angular app (ANGULAR_ORIGIN), which owns the reset page.
#
# deliver_later hands the email to a background job, so the request answers
# just as fast whether or not the address has an account. Which service
# actually sends the mail is set per environment (config/environments); the
# production provider isn't chosen yet.
class PasswordResetMailerAdapter
  include PasswordResetNotifierPort

  def initialize(frontend_origin: ENV.fetch("ANGULAR_ORIGIN", "http://localhost:4200"))
    @frontend_origin = frontend_origin.chomp("/")
  end

  def send_reset(email_address:, token:)
    url = "#{@frontend_origin}/reset-password?#{URI.encode_www_form(token: token)}"
    PasswordsMailer.reset(email_address, url).deliver_later
  end
end
