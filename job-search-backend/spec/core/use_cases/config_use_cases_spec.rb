require "rails_helper"

RSpec.describe "Config use cases" do
  let(:repository) { Fakes::ConfigRepository.new(compare_prompt: "Score honestly.") }

  describe UseCases::GetConfig do
    it "returns the account's config row" do
      cfg = described_class.new(repository: repository).call

      expect(cfg).to be_a(Domain::AppConfig)
      expect(cfg.compare_prompt).to eq("Score honestly.")
    end
  end

  describe UseCases::UpdateConfig do
    subject(:use_case) { described_class.new(repository: repository) }

    it "updates the given config fields together" do
      cfg = use_case.call(delimiter: "@@@d@@@", compare_prompt: "score it")

      expect(cfg.delimiter).to eq("@@@d@@@")
      expect(cfg.compare_prompt).to eq("score it")
    end

    it "ignores unknown fields" do
      cfg = use_case.call(compare_prompt: "x", hacker: "nope")

      expect(cfg.compare_prompt).to eq("x")
    end

    it "won't change the storage folder, which only the server sets" do
      expect { use_case.call(local_app_data: "/etc") }.to raise_error(Errors::ValidationFailed, /no config fields/)
    end

    it "rejects an empty update" do
      expect { use_case.call }.to raise_error(Errors::ValidationFailed)
    end

    it "rejects a blank delimiter" do
      expect { use_case.call(delimiter: "   ") }.to raise_error(Errors::ValidationFailed, /delimiter/)
    end
  end
end
