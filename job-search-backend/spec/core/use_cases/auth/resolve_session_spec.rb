require "rails_helper"

RSpec.describe UseCases::ResolveSession do
  subject(:use_case) { described_class.new(sessions: sessions, users: users, clock: -> { now }) }

  let(:now) { Time.zone.parse("2026-12-10 12:00") }
  let(:users) { Fakes::UserRepository.new }
  let(:sessions) { Fakes::SessionRepository.new }
  let!(:user) { users.add(email_address: "ben@example.com", password: "x") }

  it "returns the session and its account" do
    session = sessions.create(user_id: user.id, ip_address: nil, user_agent: nil, created_at: now - 3600)

    expect(use_case.call(session_id: session.id)).to eq(session: session, user: user)
  end

  it "returns nil without a session id, or for an unknown one" do
    expect(use_case.call(session_id: nil)).to be_nil
    expect(use_case.call(session_id: 404)).to be_nil
  end

  it "ends a session older than 7 days" do
    session = sessions.create(user_id: user.id, ip_address: nil, user_agent: nil, created_at: now - (7 * 86_400) - 1)

    expect(use_case.call(session_id: session.id)).to be_nil
    expect(sessions.find(session.id)).to be_nil
  end

  it "ends the session of an account that has been locked since" do
    session = sessions.create(user_id: user.id, ip_address: nil, user_agent: nil, created_at: now)
    users.record_failed_login(id: user.id, lock_after: 1)

    expect(use_case.call(session_id: session.id)).to be_nil
    expect(sessions.find(session.id)).to be_nil
  end
end
