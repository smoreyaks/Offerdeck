# ActiveRecord-backed implementation of InviteRepositoryPort. Stores only the
# token's digest, never the token itself.
class InviteDatabaseAdapter
  include InviteRepositoryPort

  def create(token_digest:, expires_at:, note:, created_by_user_id:)
    to_entity(Invite.create!(
      token_digest: token_digest, expires_at: expires_at, note: note.presence, created_by_user_id: created_by_user_id
    ))
  end

  def find_by_digest(token_digest)
    record = Invite.find_by(token_digest: token_digest)
    record && to_entity(record)
  end

  # The used_at IS NULL condition makes this a compare-and-set: of two sign-ups
  # racing on one link, only one updates a row.
  def mark_used(id:, user_id:)
    now = Time.current
    Invite.where(id: id, used_at: nil).update_all(used_at: now, used_by_user_id: user_id, updated_at: now) == 1
  end

  def all
    Invite.order(created_at: :desc, id: :desc).map { |record| to_entity(record) }
  end

  private

  MEMBERS = Domain::Invite.members.freeze

  def to_entity(record)
    Domain::Invite.new(**record.attributes.symbolize_keys.slice(*MEMBERS))
  end
end
