# ActiveRecord-backed implementation of SignInLogPort.
class SignInLogDatabaseAdapter
  include SignInLogPort

  def record(email_address:, outcome:, user_id:, ip_address:, user_agent:)
    SignInEvent.create!(
      email_address: email_address.to_s.strip.downcase.first(255),
      outcome: outcome,
      user_id: user_id,
      ip_address: ip_address,
      user_agent: user_agent.to_s.first(255)
    )
  end

  def recent(limit:)
    SignInEvent.order(created_at: :desc, id: :desc).limit(limit).map { |record| to_entity(record) }
  end

  private

  MEMBERS = Domain::SignInEvent.members.freeze

  def to_entity(record)
    Domain::SignInEvent.new(**record.attributes.symbolize_keys.slice(*MEMBERS))
  end
end
