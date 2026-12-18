require "rails_helper"

RSpec.describe "Admin page API", type: :request do
  describe "as a normal account" do
    it "answers 404 on every admin route, as if it didn't exist" do
      get "/admin/invites"
      expect(response).to have_http_status(:not_found)

      post "/admin/invites", params: { note: "x" }
      expect(response).to have_http_status(:not_found)
      expect(Invite.count).to eq(0)
    end
  end

  describe "as the admin" do
    before do
      User.find(test_user.id).update_columns(admin: true)
    end

    it "creates an invite and shows its link once" do
      post "/admin/invites", params: { note: "For Sam" }

      expect(response).to have_http_status(:created)
      expect(response.parsed_body["invite_url"]).to match(%r{\Ahttp://localhost:4200/signup\?invite=\S{40,}\z})
      expect(response.parsed_body["invite"]).to include("note" => "For Sam", "status" => "open")

      get "/admin/invites"
      expect(response.parsed_body.first.keys).not_to include("token", "token_digest")
    end

    it "lists accounts and unlocks a locked one" do
      locked = create_user(email_address: "sam@example.com")
      locked.update_columns(locked_at: Time.current, failed_login_attempts: 10)

      get "/admin/users"
      expect(response.parsed_body.find { |u| u["email_address"] == "sam@example.com" }["locked"]).to be(true)

      patch "/admin/users/#{locked.id}/unlock"
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include("locked" => false, "failed_login_attempts" => 0)
    end

    it "shows the sign-in log" do
      get "/admin/sign_in_events"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.first).to include("email_address" => "ben@example.com", "outcome" => "success")
    end
  end
end
