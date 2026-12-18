require "rails_helper"

RSpec.describe UseCases::SignIn do
  subject(:use_case) do
    described_class.new(users: users, sessions: sessions, sign_in_log: log, unit_of_work: Fakes::UnitOfWork.new)
  end

  let(:users) { Fakes::UserRepository.new }
  let(:sessions) { Fakes::SessionRepository.new }
  let(:log) { Fakes::SignInLog.new }
  let!(:user) { users.add(email_address: "ben@example.com", password: "a long enough password") }

  def sign_in(password: "a long enough password", email: "ben@example.com")
    use_case.call(email_address: email, password: password, ip_address: "1.2.3.4", user_agent: "rspec")
  end

  it "creates a session for the right email and password" do
    session = sign_in

    expect(session).to be_a(Domain::Session)
    expect(session.user_id).to eq(user.id)
    expect(log.events.last).to include(outcome: "success", user_id: user.id, ip_address: "1.2.3.4")
  end

  it "matches the email whatever its case or spacing" do
    expect(sign_in(email: "  BEN@Example.com ")).to be_a(Domain::Session)
  end

  it "keeps one active session per account: signing in ends the older one" do
    first = sign_in
    second = sign_in

    expect(sessions.find(first.id)).to be_nil
    expect(sessions.for_user(user.id)).to eq([second])
  end

  it "gives one message for a wrong password and an unknown email" do
    expect { sign_in(password: "wrong password!!") }.to raise_error(Errors::Unauthenticated, described_class::INVALID)
    expect { sign_in(email: "nobody@example.com") }.to raise_error(Errors::Unauthenticated, described_class::INVALID)
    expect(log.events.map { |e| e[:outcome] }).to eq(%w[failure failure])
    expect(log.events.last[:user_id]).to be_nil
  end

  it "counts failed attempts and clears the count after a successful sign-in" do
    3.times { expect { sign_in(password: "wrong password!!") }.to raise_error(Errors::Unauthenticated) }
    expect(users.find(user.id).failed_login_attempts).to eq(3)

    sign_in
    expect(users.find(user.id).failed_login_attempts).to eq(0)
  end

  it "locks the account on the 10th failed attempt" do
    9.times { expect { sign_in(password: "wrong password!!") }.to raise_error(Errors::Unauthenticated) }
    expect(users.find(user.id)).not_to be_locked

    expect { sign_in(password: "wrong password!!") }.to raise_error(Errors::Unauthenticated)
    expect(users.find(user.id)).to be_locked
    expect(log.events.last[:outcome]).to eq("locked")
  end

  context "when the account is locked" do
    before { users.record_failed_login(id: user.id, lock_after: 1) }

    it "refuses even the right password, and says it's locked" do
      expect { sign_in }.to raise_error(Errors::AccountLocked, /Ask the admin/)
      expect(sessions.rows).to be_empty
    end

    it "gives a wrong password the usual message, so the lock doesn't confirm the address" do
      expect { sign_in(password: "wrong password!!") }.to raise_error(Errors::Unauthenticated, described_class::INVALID)
    end

    it "stays locked after the right password; only the admin can unlock it" do
      expect { sign_in }.to raise_error(Errors::AccountLocked)
      expect(users.find(user.id)).to be_locked
    end
  end
end
