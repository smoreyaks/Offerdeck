require "rails_helper"

RSpec.describe ApiUsageDatabaseAdapter do
  subject(:adapter) { described_class.new(user_id: test_user.id, clock: -> { now }) }

  let(:now) { Time.zone.parse("2026-12-10 03:00 UTC") }

  it "honors the UsageMeterPort contract" do
    expect(adapter).to be_a(UsageMeterPort)
  end

  it "allows calls up to the limit, then refuses" do
    expect(3.times.map { adapter.consume(kind: "search", limit: 3) }).to all(be(true))
    expect(adapter.consume(kind: "search", limit: 3)).to be(false)
    expect(ApiUsage.find_by(user_id: test_user.id, kind: "search").count).to eq(3)
  end

  it "counts each kind and each account separately" do
    adapter.consume(kind: "search", limit: 1)

    expect(adapter.consume(kind: "compare", limit: 1)).to be(true)
    expect(described_class.new(user_id: create_user.id, clock: -> { now }).consume(kind: "search", limit: 1)).to be(true)
  end

  it "starts again the next day, counted in Sydney time" do
    adapter.consume(kind: "search", limit: 1)
    # 03:00 UTC is 14:00 in Sydney; 13:30 UTC is already the next day there.
    next_day = described_class.new(user_id: test_user.id, clock: -> { now + 10.5.hours })

    expect(next_day.consume(kind: "search", limit: 1)).to be(true)
  end

  it "refuses everything when the limit is 0" do
    expect(adapter.consume(kind: "search", limit: 0)).to be(false)
  end
end
