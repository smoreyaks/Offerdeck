require "rails_helper"

RSpec.describe "Password reset use cases" do
  let(:users) { Fakes::UserRepository.new }
  let(:sessions) { Fakes::SessionRepository.new }
  let(:notifier) { Fakes::PasswordResetNotifier.new }
  let!(:user) { users.add(email_address: "ben@example.com", password: "old password here") }

  describe UseCases::RequestPasswordReset do
    subject(:use_case) { described_class.new(users: users, notifier: notifier) }

    it "emails a reset link to an address with an account" do
      expect(use_case.call(email_address: "Ben@example.com")).to be_nil

      expect(notifier.sent.size).to eq(1)
      expect(notifier.sent.first[:email_address]).to eq("ben@example.com")
    end

    it "answers the same, and sends nothing, for an address without one" do
      expect(use_case.call(email_address: "nobody@example.com")).to be_nil
      expect(notifier.sent).to be_empty
    end
  end

  describe UseCases::ResetPassword do
    subject(:use_case) { described_class.new(users: users, sessions: sessions, unit_of_work: Fakes::UnitOfWork.new) }

    let(:token) { users.password_reset_token(id: user.id) }

    it "sets the new password and signs the account out everywhere" do
      sessions.create(user_id: user.id, ip_address: nil, user_agent: nil)

      use_case.call(token: token, password: "brand new password")

      expect(users.passwords[user.id]).to eq("brand new password")
      expect(sessions.for_user(user.id)).to be_empty
    end

    it "works only once" do
      use_case.call(token: token, password: "brand new password")

      expect { use_case.call(token: token, password: "another new password") }
        .to raise_error(Errors::ValidationFailed, /invalid or has expired/)
    end

    it "rejects a bad token" do
      expect { use_case.call(token: "nope", password: "brand new password") }.to raise_error(Errors::ValidationFailed)
    end

    it "rejects a password under 12 characters" do
      expect { use_case.call(token: token, password: "too short") }.to raise_error(Errors::ValidationFailed, /12/)
    end

    it "doesn't unlock a locked account" do
      users.record_failed_login(id: user.id, lock_after: 1)

      use_case.call(token: token, password: "brand new password")

      expect(users.find(user.id)).to be_locked
    end
  end
end
