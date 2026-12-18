require "rails_helper"

RSpec.describe UseCases::SignUp do
  subject(:use_case) do
    described_class.new(invites: invites, users: users, sessions: sessions, sign_in_log: Fakes::SignInLog.new,
                        unit_of_work: Fakes::UnitOfWork.new, clock: -> { now })
  end

  let(:now) { Time.zone.parse("2026-12-10 12:00") }
  let(:invites) { Fakes::InviteRepository.new }
  let(:users) { Fakes::UserRepository.new }
  let(:sessions) { Fakes::SessionRepository.new }
  let(:token) { "invite-token" }
  let!(:invite) do
    invites.create(token_digest: Domain::Invite.digest(token), expires_at: now + 86_400, note: nil, created_by_user_id: nil)
  end

  def sign_up(token: self.token, email: "new@example.com", password: "a long enough password")
    use_case.call(token: token, email_address: email, password: password)
  end

  it "creates the account, uses up the invite and signs the account in" do
    session = sign_up

    user = users.find_by_email("new@example.com")
    expect(session.user_id).to eq(user.id)
    expect(invites.rows.first.used_by_user_id).to eq(user.id)
  end

  it "won't use an invite twice" do
    sign_up
    expect { sign_up(email: "second@example.com") }.to raise_error(Errors::ValidationFailed, /already used/)
    expect(users.find_by_email("second@example.com")).to be_nil
  end

  it "rejects an unknown or missing token" do
    expect { sign_up(token: "made-up") }.to raise_error(Errors::ValidationFailed, /invalid/)
    expect { sign_up(token: "") }.to raise_error(Errors::ValidationFailed, /invalid/)
  end

  it "rejects an invite older than its 2 weeks" do
    invites.rows[0] = invite.with(expires_at: now - 1)

    expect { sign_up }.to raise_error(Errors::ValidationFailed, /expired/)
  end

  it "rejects a password under 12 characters and leaves the invite unused" do
    expect { sign_up(password: "short pass") }.to raise_error(Errors::ValidationFailed, /at least 12/)
    expect(invites.rows.first).not_to be_used
  end

  it "rejects an email that already has an account" do
    users.add(email_address: "new@example.com", password: "x")

    expect { sign_up }.to raise_error(Errors::ValidationFailed, /taken/)
  end
end
