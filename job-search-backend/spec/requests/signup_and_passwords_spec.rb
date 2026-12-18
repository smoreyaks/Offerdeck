require "rails_helper"

RSpec.describe "Sign-up and password reset", :signed_out, type: :request do
  include ActiveJob::TestHelper

  describe "POST /signup" do
    let(:token) { Container.create_invite.call(created_by_user_id: nil)[:token] }

    def sign_up(email: "new@example.com", password: "a long enough password", invite: token)
      post "/signup", params: { token: invite, email_address: email, password: password }, as: :json
    end

    it "creates the account from a one-time invite and signs it in" do
      sign_up

      expect(response).to have_http_status(:created)
      expect(response.parsed_body["user"]["email_address"]).to eq("new@example.com")
      get "/session"
      expect(response).to have_http_status(:ok)
    end

    it "refuses the same invite link a second time" do
      sign_up
      sign_up(email: "second@example.com")

      expect(response).to have_http_status(:unprocessable_content)
      expect(User.where(email_address: "second@example.com")).to be_empty
    end

    it "refuses a password under 12 characters" do
      sign_up(password: "too short")

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["error"]).to match(/12 characters/)
    end

    it "refuses a made-up token" do
      sign_up(invite: "made-up")

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "password reset by email" do
    around do |example|
      original = ActiveJob::Base.queue_adapter
      ActiveJob::Base.queue_adapter = :test
      example.run
    ensure
      ActiveJob::Base.queue_adapter = original
    end

    before { ActionMailer::Base.deliveries.clear }

    it "emails a link to the Angular reset page, then the link sets a new password" do
      perform_enqueued_jobs do
        post "/passwords", params: { email_address: test_user.email_address }, as: :json
      end
      expect(response).to have_http_status(:accepted)

      mail = ActionMailer::Base.deliveries.last
      expect(mail.to).to eq([test_user.email_address])
      link = mail.text_part.body.to_s[%r{http://localhost:4200/reset-password\?token=\S+}]
      expect(link).to be_present

      token = URI.decode_www_form(URI(link).query).to_h["token"]
      patch "/passwords", params: { token: token, password: "my new password!" }, as: :json
      expect(response).to have_http_status(:ok)

      post "/session", params: { email_address: test_user.email_address, password: "my new password!" }, as: :json
      expect(response).to have_http_status(:created)
    end

    it "answers the same for an address without an account, and sends nothing" do
      perform_enqueued_jobs do
        post "/passwords", params: { email_address: "nobody@example.com" }, as: :json
      end

      expect(response).to have_http_status(:accepted)
      expect(ActionMailer::Base.deliveries).to be_empty
    end

    it "refuses a bad token" do
      patch "/passwords", params: { token: "nope", password: "my new password!" }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end
