# Used only inside UserDatabaseAdapter (and the rake tasks). Follows the Rails 8
# authentication generator: has_secure_password (bcrypt) plus its built-in
# password reset tokens, which expire after 15 minutes and stop working once
# the password changes.
class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :delete_all

  normalizes :email_address, with: ->(email) { email.strip.downcase }

  validates :email_address, presence: true, uniqueness: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP }
  # Domain::PasswordPolicy is the rule core checks; this repeats the minimum so
  # no path into the table (rake tasks, console) can store a short password.
  validates :password, length: { minimum: Domain::PasswordPolicy::MIN_LENGTH }, allow_nil: true
end
