require "rails_helper"

# Login plan step 4: every read filters by the account and every insert stamps
# it, so one account's rows are invisible to another.
RSpec.describe "Account-scoped database adapters" do
  let(:other) { create_user }

  it "lists only the account's own rows" do
    create_job_listing(url: "https://seek.com/mine")
    create_job_listing(user: other, url: "https://seek.com/theirs")
    create_resume
    create_resume(user: other)

    expect(JobListingDatabaseAdapter.new(user_id: test_user.id).all.map(&:url)).to eq(["https://seek.com/mine"])
    expect(ResumeDatabaseAdapter.new(user_id: test_user.id).all.size).to eq(1)
  end

  it "treats another account's row as not found" do
    theirs = create_resume(user: other)
    their_job = create_job_listing(user: other)

    expect { ResumeDatabaseAdapter.new(user_id: test_user.id).find(theirs.id) }.to raise_error(Errors::NotFound)
    expect { JobListingDatabaseAdapter.new(user_id: test_user.id).set_joe_status(id: their_job.id, joe_status: 2) }
      .to raise_error(Errors::NotFound)
  end

  it "won't update another account's tracking row" do
    job = create_job_listing(user: other)
    resume = create_resume(user: other)
    entry = create_tracking(job: job, resume: resume, comparison: create_comparison(resume: resume, job: job, user: other),
                            cover: create_cover_letter(user: other), user: other)

    expect { TrackingDatabaseAdapter.new(user_id: test_user.id).update(id: entry.id, changed_fields: { applied: true }) }
      .to raise_error(Errors::NotFound)
    expect(Tracking.find(entry.id).applied).to be(false)
  end

  it "stamps new rows with the account" do
    resume = create_resume

    expect(Resume.find(resume.id).user_id).to eq(test_user.id)
  end
end
