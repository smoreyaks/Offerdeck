require "rails_helper"

RSpec.describe ConfigDatabaseAdapter do
  subject(:adapter) { described_class.new(user_id: test_user.id) }

  it "honors the ConfigRepositoryPort contract" do
    expect(adapter).to be_a(ConfigRepositoryPort)
  end

  describe "#current" do
    it "returns the account's config row as a Domain::AppConfig" do
      seed_config(compare_prompt: "mine")

      cfg = adapter.current

      expect(cfg).to be_a(Domain::AppConfig)
      expect(cfg.delimiter).to eq("@@@startdelim@@@")
      expect(cfg.compare_prompt).to eq("mine")
    end

    it "creates the account's row with the default Compare prompt on first use" do
      expect { adapter.current }.to change { Config.where(user_id: test_user.id).count }.from(0).to(1)
      expect(adapter.current.compare_prompt).to eq(Domain::AppConfig::DEFAULT_COMPARE_PROMPT)
    end

    it "ignores other accounts' rows" do
      seed_config(user: create_user, compare_prompt: "theirs")

      expect(adapter.current.compare_prompt).not_to eq("theirs")
    end
  end

  describe "#update" do
    it "updates the given fields and returns the updated entity" do
      seed_config

      cfg = adapter.update(delimiter: "@@@x@@@", compare_prompt: "score it honestly")

      expect(cfg.delimiter).to eq("@@@x@@@")
      expect(cfg.compare_prompt).to eq("score it honestly")
      expect(Config.find_by(user_id: test_user.id).compare_prompt).to eq("score it honestly")
    end
  end
end
