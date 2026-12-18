require "rails_helper"

RSpec.describe "Daily limits on metered calls", type: :request do
  around do |example|
    originals = ENV.to_h.slice("DAILY_SEARCH_LIMIT", "RAPIDAPI_KEY")
    ENV["DAILY_SEARCH_LIMIT"] = "1"
    ENV["RAPIDAPI_KEY"] = "test-key"
    example.run
  ensure
    %w[DAILY_SEARCH_LIMIT RAPIDAPI_KEY].each { |key| ENV[key] = originals[key] }
  end

  it "answers 429 with a plain message once today's searches are used up" do
    stub_request(:get, /jsearch\.p\.rapidapi\.com/)
      .to_return(status: 200, body: { status: "OK", data: { jobs: [] } }.to_json)

    get "/jobs/search", params: { keyword: "ruby", source: "jsearch" }
    expect(response).to have_http_status(:ok)

    get "/jobs/search", params: { keyword: "ruby", source: "jsearch" }
    expect(response).to have_http_status(:too_many_requests)
    expect(response.parsed_body["error"]).to eq("you've reached today's limit of 1 searches. It resets at midnight")
  end
end
