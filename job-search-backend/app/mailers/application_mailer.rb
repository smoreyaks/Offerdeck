class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAIL_FROM", "Offerdeck <no-reply@offerdeck.invalid>") }
  layout "mailer"
end
