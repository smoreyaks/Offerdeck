# ActiveRecord-backed implementation of SessionRepositoryPort.
class SessionDatabaseAdapter
  include SessionRepositoryPort

  def create(user_id:, ip_address:, user_agent:)
    to_entity(Session.create!(user_id: user_id, ip_address: ip_address, user_agent: user_agent.to_s.first(255)))
  end

  def find(id)
    record = Session.find_by(id: id)
    record && to_entity(record)
  end

  def delete(id)
    Session.where(id: id).delete_all
  end

  def delete_all_for_user(user_id)
    Session.where(user_id: user_id).delete_all
  end

  private

  MEMBERS = Domain::Session.members.freeze

  def to_entity(record)
    Domain::Session.new(**record.attributes.symbolize_keys.slice(*MEMBERS))
  end
end
