require "rails_helper"

RSpec.describe "Sign-in and sessions", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  def sign_in_request(email: test_user.email_address, password: RecordFactory::TEST_PASSWORD)
    post "/session", params: { email_address: email, password: password }, as: :json
  end

  describe "without a session", :signed_out do
    it "answers 401 on every app route" do
      get "/jobs/savedList"
      expect(response).to have_http_status(:unauthorized)

      get "/session"
      expect(response).to have_http_status(:unauthorized)
    end

    it "still answers the health check" do
      get "/up"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /session", :signed_out do
    it "signs in and sets a signed, HTTP-only, SameSite=Lax cookie that lasts 7 days" do
      sign_in_request

      expect(response).to have_http_status(:created)
      expect(response.parsed_body["user"]).to include("email_address" => "ben@example.com", "admin" => false)
      expect(response.parsed_body["csrf_token"]).to be_present

      cookie = response.headers["Set-Cookie"].to_s
      expect(cookie).to include("offerdeck_session=", "httponly", "samesite=lax")
      expires = Time.httpdate(cookie[/expires=([^;]+)/i, 1])
      expect(expires).to be_within(1.minute).of(7.days.from_now)
    end

    it "gives one message for a wrong password and an unknown email" do
      sign_in_request(password: "wrong password!!")
      wrong_password = response.parsed_body["error"]
      sign_in_request(email: "nobody@example.com")

      expect(response).to have_http_status(:unauthorized)
      expect(response.parsed_body["error"]).to eq(wrong_password)
    end

    it "only takes JSON, so a cross-site HTML form can't sign someone in" do
      post "/session", params: { email_address: test_user.email_address, password: RecordFactory::TEST_PASSWORD }

      expect(response).to have_http_status(:unsupported_media_type)
    end

    it "locks the account after 10 failed attempts, then refuses the right password too" do
      10.times { sign_in_request(password: "wrong password!!") }
      RATE_LIMIT_STORE.clear

      sign_in_request
      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body["error"]).to match(/locked/)
    end

    it "limits sign-in attempts from one IP to 10 in 3 minutes" do
      10.times { sign_in_request(email: "nobody@example.com") }

      sign_in_request
      expect(response).to have_http_status(:too_many_requests)
    end

    it "logs every attempt" do
      sign_in_request(password: "wrong password!!")
      sign_in_request

      expect(SignInEvent.order(:id).pluck(:outcome)).to eq(%w[failure success])
    end
  end

  describe "one active session per account" do
    it "signs the earlier device out when the account signs in again" do
      first_cookie = cookies[:offerdeck_session]

      sign_in_as(test_user)
      get "/session"
      expect(response).to have_http_status(:ok)

      cookies[:offerdeck_session] = first_cookie
      get "/session"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /session" do
    it "returns the account and a CSRF token" do
      get "/session"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["user"]["email_address"]).to eq("ben@example.com")
      expect(response.parsed_body["csrf_token"]).to eq(@csrf_token)
    end

    it "treats a session older than 7 days as signed out" do
      travel_to(8.days.from_now) do
        get "/session"
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "CSRF protection" do
    it "refuses a signed-in write without the token" do
      patch "/config/saveAll", params: { compare_prompt: "x" }, headers: { "X-CSRF-Token" => "" }

      expect(response).to have_http_status(:forbidden)
    end

    it "refuses a token from another session" do
      old_token = @csrf_token
      sign_in_as(test_user)

      patch "/config/saveAll", params: { compare_prompt: "x" }, headers: { "X-CSRF-Token" => old_token }
      expect(response).to have_http_status(:forbidden)
    end

    it "doesn't need a token to read" do
      get "/config", headers: { "X-CSRF-Token" => "" }

      expect(response).to have_http_status(:ok)
    end
  end

  describe "DELETE /session" do
    it "signs out and the old cookie stops working" do
      cookie = cookies[:offerdeck_session]

      delete "/session"
      expect(response).to have_http_status(:no_content)

      cookies[:offerdeck_session] = cookie
      get "/session"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "a session whose account gets locked" do
    it "stops working straight away" do
      User.find(test_user.id).update_columns(locked_at: Time.current)

      get "/jobs/savedList"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
