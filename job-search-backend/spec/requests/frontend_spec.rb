require "rails_helper"
require "tmpdir"

# Rails serves the built Angular page on browser page loads, so the app and the
# API share one address (PRD: merge the two Render services).
RSpec.describe "Angular app page", type: :request do
  let(:browser_accept) { "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" }
  let(:angular_accept) { "application/json, text/plain, */*" }

  around do |example|
    Dir.mktmpdir do |dir|
      index = File.join(dir, "index.html")
      File.write(index, "<!doctype html><app-root></app-root>")
      original = Rails.configuration.x.frontend_index
      Rails.configuration.x.frontend_index = index
      example.run
    ensure
      Rails.configuration.x.frontend_index = original
    end
  end

  def expect_app_page
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/html")
    expect(response.body).to include("<app-root>")
    expect(response.headers["Cache-Control"]).to include("no-cache")
  end

  context "signed out", :signed_out do
    it "serves the app at the root address" do
      get "/", headers: { "Accept" => browser_accept }
      expect_app_page
    end

    it "serves the app on a refresh of a page that shares its path with an API route" do
      get "/tracking", headers: { "Accept" => browser_accept }
      expect_app_page
    end

    it "serves the app for the sign-up link and unknown addresses" do
      get "/signup?invite=abc", headers: { "Accept" => browser_accept }
      expect_app_page

      get "/no/such/page", headers: { "Accept" => browser_accept }
      expect_app_page
    end

    it "still answers Angular's API calls with JSON" do
      get "/tracking", headers: { "Accept" => angular_accept }
      expect(response).to have_http_status(:unauthorized)
      expect(response.media_type).to eq("application/json")
    end

    it "answers 404 when the app hasn't been built (development, tests)" do
      Rails.configuration.x.frontend_index = "/nonexistent/index.html"
      get "/", headers: { "Accept" => browser_accept }
      expect(response).to have_http_status(:not_found)
    end
  end

  it "leaves the PDF links to the API when opened as a page" do
    post "/resume/upload", params: {
      file: Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/sample.pdf"), "application/pdf"),
      file_name: "sample.pdf", version_note: "v1", extracted_text: "t"
    }
    get "/resumes/#{response.parsed_body["id"]}/file", headers: { "Accept" => browser_accept }

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("application/pdf")
  end
end
