require "rails_helper"

RSpec.describe "Admin use cases" do
  let(:now) { Time.zone.parse("2026-12-10 12:00") }

  describe UseCases::CreateInvite do
    let(:invites) { Fakes::InviteRepository.new }

    it "returns a token and stores only its digest, expiring in 2 weeks" do
      result = described_class.new(invites: invites, clock: -> { now }).call(created_by_user_id: 1, note: " For Sam ")

      expect(result[:token]).to be_a(String)
      expect(result[:token].length).to be >= 40
      expect(invites.find_by_digest(Domain::Invite.digest(result[:token]))).to eq(result[:invite])
      expect(result[:invite].expires_at).to eq(now + 14.days)
      expect(result[:invite].note).to eq("For Sam")
    end

    it "makes a different token every time" do
      use_case = described_class.new(invites: invites)

      expect(use_case.call(created_by_user_id: 1)[:token]).not_to eq(use_case.call(created_by_user_id: 1)[:token])
    end
  end

  describe UseCases::UnlockUser do
    it "clears the lock and the failed-attempt count" do
      users = Fakes::UserRepository.new
      user = users.add(email_address: "ben@example.com", password: "x")
      users.record_failed_login(id: user.id, lock_after: 1)

      unlocked = described_class.new(users: users).call(id: user.id)

      expect(unlocked).not_to be_locked
      expect(unlocked.failed_login_attempts).to eq(0)
    end
  end
end
