# Request specs run signed in as test_user, the way the Angular app does:
# sign in through POST /session, keep the cookie, and send the CSRF token from
# the response on every write. Tag an example or group with :signed_out to
# start without a session.
module AuthHelpers
  def sign_in_as(user, password: RecordFactory::TEST_PASSWORD)
    post "/session", params: { email_address: user.email_address, password: password }, as: :json
    expect(response).to have_http_status(:created), "sign-in failed: #{response.body}"
    @csrf_token = response.parsed_body["csrf_token"]
  end

  # Adds the CSRF header to every write while signed in.
  %i[post patch put delete].each do |verb|
    define_method(verb) do |path, **options|
      if @csrf_token
        options[:headers] = { AuthHelpers::CSRF_HEADER => @csrf_token }.merge(options[:headers] || {})
      end
      super(path, **options)
    end
  end

  CSRF_HEADER = "X-CSRF-Token".freeze
end

RSpec.configure do |config|
  config.prepend AuthHelpers, type: :request

  # The sign-in rate limit counts per IP; every request spec comes from the
  # same one, so start each example with a clean count.
  config.before { RATE_LIMIT_STORE.clear }

  config.before(type: :request) do |example|
    sign_in_as(test_user) unless example.metadata[:signed_out]
  end
end
