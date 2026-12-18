require "rails_helper"

RSpec.describe InviteDatabaseAdapter do
  subject(:adapter) { described_class.new }

  let(:invite) do
    adapter.create(token_digest: Domain::Invite.digest("t"), expires_at: 2.weeks.from_now, note: "Sam", created_by_user_id: nil)
  end

  it "honors the InviteRepositoryPort contract" do
    expect(adapter).to be_a(InviteRepositoryPort)
  end

  it "stores the digest, not the token, and finds the invite by it" do
    invite

    expect(Invite.first.token_digest).to eq(Domain::Invite.digest("t"))
    expect(adapter.find_by_digest(Domain::Invite.digest("t"))).to eq(invite)
  end

  it "marks an invite used only once" do
    expect(adapter.mark_used(id: invite.id, user_id: test_user.id)).to be(true)
    expect(adapter.mark_used(id: invite.id, user_id: create_user.id)).to be(false)
    expect(adapter.find_by_digest(Domain::Invite.digest("t")).used_by_user_id).to eq(test_user.id)
  end
end
