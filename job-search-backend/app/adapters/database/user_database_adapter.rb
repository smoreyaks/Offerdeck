# ActiveRecord-backed implementation of UserRepositoryPort. Passwords are
# hashed with bcrypt through has_secure_password; nothing outside this adapter
# ever sees a password digest.
class UserDatabaseAdapter
  include UserRepositoryPort

  def find(id)
    to_entity(find_record(id))
  end

  def find_by_email(email_address)
    record = User.find_by(email_address: email_address.to_s.strip.downcase)
    record && to_entity(record)
  end

  def all
    User.order(:created_at, :id).map { |record| to_entity(record) }
  end

  def check_credentials(email_address:, password:)
    record = User.find_by(email_address: email_address.to_s.strip.downcase)
    if record.nil?
      # Spend the same bcrypt time as a real check, so a missing account
      # answers no faster than a wrong password.
      BCrypt::Password.new(self.class.dummy_digest).is_password?(password.to_s)
      return { user: nil, password_ok: false }
    end

    { user: to_entity(record), password_ok: record.authenticate(password.to_s) != false }
  end

  def create(email_address:, password:)
    to_entity(User.create!(email_address: email_address, password: password))
  rescue ActiveRecord::RecordInvalid => e
    raise Errors::ValidationFailed, e.record.errors.full_messages.to_sentence
  rescue ActiveRecord::RecordNotUnique
    raise Errors::ValidationFailed, "Email address has already been taken"
  end

  # One UPDATE, so two failed attempts at once can't both read the old count.
  # The right-hand side sees the row's values from before the update.
  def record_failed_login(id:, lock_after:)
    now = Time.current
    User.where(id: id).update_all([<<~SQL.squish, lock_after, now, now])
      failed_login_attempts = failed_login_attempts + 1,
      locked_at = CASE WHEN locked_at IS NULL AND failed_login_attempts + 1 >= ? THEN ? ELSE locked_at END,
      updated_at = ?
    SQL
    find(id)
  end

  def reset_failed_logins(id:)
    User.where(id: id).where.not(failed_login_attempts: 0).update_all(failed_login_attempts: 0, updated_at: Time.current)
  end

  def unlock(id:)
    record = find_record(id)
    record.update_columns(locked_at: nil, failed_login_attempts: 0, updated_at: Time.current)
    to_entity(record)
  end

  def password_reset_token(id:)
    find_record(id).password_reset_token
  end

  def find_by_password_reset_token(token)
    record = User.find_by_password_reset_token(token.to_s)
    record && to_entity(record)
  end

  def update_password(id:, password:)
    record = find_record(id)
    record.update!(password: password)
    to_entity(record)
  rescue ActiveRecord::RecordInvalid => e
    raise Errors::ValidationFailed, e.record.errors.full_messages.to_sentence
  end

  def self.dummy_digest
    @dummy_digest ||= BCrypt::Password.create("not a real password", cost: BCrypt::Engine.cost)
  end

  private

  MEMBERS = Domain::User.members.freeze

  def find_record(id)
    User.find_by(id: id) || raise(Errors::NotFound, "account #{id} not found")
  end

  def to_entity(record)
    Domain::User.new(**record.attributes.symbolize_keys.slice(*MEMBERS))
  end
end
