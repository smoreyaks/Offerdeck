require "rails_helper"

# The metered use cases: each counts against the account's daily allowance and
# stops with Errors::RateLimited, before calling the outside API, once it's used up.
RSpec.describe "Daily limits on metered calls" do
  let(:limits) { Domain::UsageLimits.new(searches: 2, compares: 1, refreshes: 1) }
  let(:meter) { Fakes::UsageMeter.new }

  describe UseCases::SearchJobs do
    let(:source) { Fakes::JobSource.new(results: []) }
    let(:use_case) { described_class.new(job_sources: { "jsearch" => source }, usage_meter: meter, limits: limits) }

    it "allows the daily number of searches, then refuses without calling the API" do
      2.times { use_case.call(keyword: "ruby") }
      source.instance_variable_set(:@last_args, nil)

      expect { use_case.call(keyword: "ruby") }.to raise_error(Errors::RateLimited, /limit of 2 searches/)
      expect(source.last_args).to be_nil
    end

    it "doesn't count a search that fails validation" do
      expect { use_case.call(keyword: "") }.to raise_error(Errors::ValidationFailed)
      expect(meter.counts["search"]).to eq(0)
    end
  end

  describe UseCases::CompareResumeToJob do
    let(:analyzer) { Fakes::MatchAnalyzer.new(raw: "@@@startdelim@@@80@@@enddelim@@@@@@startdelim@@@ok@@@enddelim@@@") }
    let(:use_case) do
      described_class.new(analyzer: analyzer, config: Fakes::ConfigRepository.new, usage_meter: meter, limits: limits)
    end

    it "refuses once the daily Compare runs are used up" do
      use_case.call(resume_text: "cv", job_listing: {})

      expect { use_case.call(resume_text: "cv", job_listing: {}) }.to raise_error(Errors::RateLimited, /Compare runs/)
    end
  end

  describe UseCases::RefreshListings do
    let(:use_case) do
      described_class.new(repository: Fakes::JobListingRepository.new, expiry_source: Fakes::JobExpirySource.new,
                          usage_meter: meter, limits: limits)
    end

    it "refuses once the daily refreshes are used up" do
      use_case.call

      expect { use_case.call }.to raise_error(Errors::RateLimited, /Tracking refreshes/)
    end
  end
end
