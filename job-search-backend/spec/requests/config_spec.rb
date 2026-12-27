require "rails_helper"

RSpec.describe "Config", type: :request do
  describe "GET /config" do
    it "returns the signed-in account's config row" do
      seed_config(compare_prompt: "my prompt")

      get "/config"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["compare_prompt"]).to eq("my prompt")
      expect(response.parsed_body).not_to have_key("local_app_data")
    end

    it "creates the account's row with the defaults on first use" do
      get "/config"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["delimiter"]).to eq("@@@startdelim@@@")
      expect(response.parsed_body["compare_prompt"]).to eq(Domain::AppConfig::DEFAULT_COMPARE_PROMPT)
    end

    # Production, 27 Dec 2026: db/seeds.rb makes the first row with an explicit
    # id, which leaves the id counter behind. An account's first GET /config then
    # tried to insert a row with an id already taken, and the 404 came from the
    # lookup that follows a failed insert. It must create the row regardless.
    it "creates the account's row even when the id counter is behind the table" do
      connection = ActiveRecord::Base.connection
      taken_id = connection.select_value("select nextval('config_id_seq')").to_i
      connection.execute("select setval('config_id_seq', #{taken_id - 1}, #{taken_id > 1})")
      Config.create!(id: taken_id, user_id: nil, delimiter: "@@@startdelim@@@")

      get "/config"

      expect(response).to have_http_status(:ok)
      expect(Config.find_by(user_id: test_user.id)).to be_present
    end

    it "never returns another account's config" do
      seed_config(user: create_user, compare_prompt: "someone else's prompt")

      get "/config"

      expect(response.parsed_body["compare_prompt"]).not_to eq("someone else's prompt")
    end
  end

  describe "PATCH /config/saveAll" do
    it "updates the config fields together" do
      seed_config

      patch "/config/saveAll", params: { delimiter: "@@@d@@@", compare_prompt: "score it" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["delimiter"]).to eq("@@@d@@@")
      expect(response.parsed_body["compare_prompt"]).to eq("score it")
    end

    it "ignores the storage folder, which only the server sets" do
      seed_config

      patch "/config/saveAll", params: { local_app_data: "/etc" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(Config.find_by(user_id: test_user.id).local_app_data).not_to eq("/etc")
    end

    it "returns 422 when the delimiter is blank" do
      seed_config

      patch "/config/saveAll", params: { delimiter: "   " }

      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end
