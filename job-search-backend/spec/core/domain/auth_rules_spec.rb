require "rails_helper"

RSpec.describe "Login domain rules" do
  describe Domain::PasswordPolicy do
    it "accepts 12 characters and refuses 11" do
      expect { described_class.validate!("a" * 12) }.not_to raise_error
      expect { described_class.validate!("a" * 11) }.to raise_error(Errors::ValidationFailed, /at least 12/)
    end

    it "refuses passwords longer than bcrypt reads, rather than silently cutting them" do
      expect { described_class.validate!("a" * 73) }.to raise_error(Errors::ValidationFailed, /72 bytes/)
    end
  end

  describe Domain::Invite do
    let(:now) { Time.zone.parse("2026-12-10 12:00") }

    it "reports open, used and expired" do
      open_invite = described_class.new(expires_at: now + 1)

      expect(open_invite.status(now)).to eq("open")
      expect(open_invite.with(used_at: now).status(now)).to eq("used")
      expect(open_invite.status(now + 2)).to eq("expired")
    end

    it "digests a token the same way every time, without storing the token" do
      expect(described_class.digest("abc")).to eq(described_class.digest("abc"))
      expect(described_class.digest("abc")).not_to include("abc")
    end
  end

  describe Domain::UsageLimits do
    it "reads the daily limits from the environment, with defaults" do
      limits = described_class.from_env("DAILY_SEARCH_LIMIT" => "5")

      expect(limits.searches).to eq(5)
      expect(limits.compares).to eq(20)
      expect(limits.message("search")).to eq("you've reached today's limit of 5 searches. It resets at midnight")
    end
  end
end
