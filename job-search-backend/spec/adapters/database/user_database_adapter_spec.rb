require "rails_helper"

RSpec.describe UserDatabaseAdapter do
  include ActiveSupport::Testing::TimeHelpers

  subject(:adapter) { described_class.new }

  let!(:user) { create_user(email_address: "ben@example.com") }

  it "honors the UserRepositoryPort contract" do
    expect(adapter).to be_a(UserRepositoryPort)
  end

  it "stores a bcrypt hash, never the password" do
    expect(User.find(user.id).password_digest).to start_with("$2")
    expect(User.find(user.id).password_digest).not_to include(RecordFactory::TEST_PASSWORD)
  end

  describe "#check_credentials" do
    it "finds the account and checks the password, whatever the email's case" do
      result = adapter.check_credentials(email_address: "BEN@example.com", password: RecordFactory::TEST_PASSWORD)

      expect(result[:user].id).to eq(user.id)
      expect(result[:password_ok]).to be(true)
    end

    it "reports a wrong password and a missing account" do
      expect(adapter.check_credentials(email_address: "ben@example.com", password: "nope")[:password_ok]).to be(false)
      expect(adapter.check_credentials(email_address: "x@example.com", password: "nope")).to eq(user: nil, password_ok: false)
    end

    it "never puts the password digest in the entity" do
      result = adapter.check_credentials(email_address: "ben@example.com", password: "nope")

      expect(result[:user].to_h.keys).not_to include(:password_digest)
    end
  end

  describe "#record_failed_login" do
    it "counts attempts and locks on reaching the limit, in one update" do
      2.times { adapter.record_failed_login(id: user.id, lock_after: 3) }
      expect(adapter.find(user.id)).not_to be_locked

      locked = adapter.record_failed_login(id: user.id, lock_after: 3)
      expect(locked.failed_login_attempts).to eq(3)
      expect(locked).to be_locked
    end

    it "keeps the first lock time once locked" do
      adapter.record_failed_login(id: user.id, lock_after: 1)
      first = adapter.find(user.id).locked_at

      adapter.record_failed_login(id: user.id, lock_after: 1)
      expect(adapter.find(user.id).locked_at).to eq(first)
    end
  end

  it "#unlock clears the lock and the count" do
    adapter.record_failed_login(id: user.id, lock_after: 1)

    unlocked = adapter.unlock(id: user.id)

    expect(unlocked).not_to be_locked
    expect(unlocked.failed_login_attempts).to eq(0)
  end

  describe "password reset tokens" do
    it "finds the account by its token until the password changes" do
      token = adapter.password_reset_token(id: user.id)
      expect(adapter.find_by_password_reset_token(token).id).to eq(user.id)

      adapter.update_password(id: user.id, password: "a different password")
      expect(adapter.find_by_password_reset_token(token)).to be_nil
    end

    it "stops working after 15 minutes" do
      token = adapter.password_reset_token(id: user.id)

      travel 16.minutes do
        expect(adapter.find_by_password_reset_token(token)).to be_nil
      end
    end
  end

  it "#create turns a taken email into a validation error" do
    expect { adapter.create(email_address: "BEN@example.com", password: "a long enough password") }
      .to raise_error(Errors::ValidationFailed, /taken/)
  end
end
