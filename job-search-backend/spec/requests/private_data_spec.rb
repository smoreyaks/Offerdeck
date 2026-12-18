require "rails_helper"

# Login plan steps 4 and 5: an account only ever sees and changes its own data.
RSpec.describe "Private data", type: :request do
  let(:other) { create_user }

  it "lists only the signed-in account's jobs" do
    create_job_listing(url: "https://seek.com/mine")
    create_job_listing(user: other, url: "https://seek.com/theirs")

    get "/jobs/savedList"

    expect(response.parsed_body.map { |job| job["url"] }).to eq(["https://seek.com/mine"])
  end

  it "answers 404 for another account's PDF" do
    theirs = create_resume(user: other)

    get "/resumes/#{theirs.id}/file"

    expect(response).to have_http_status(:not_found)
  end

  it "won't save an application that points at another account's resume" do
    job = create_job_listing
    cover = create_cover_letter
    theirs = create_resume(user: other)

    post "/applications/save", params: {
      resume_id: theirs.id, job_listing_id: job.id, cover_letter_id: cover.id, match_score: 80
    }

    expect(response).to have_http_status(:not_found)
    expect(Tracking.count).to eq(0)
  end

  it "won't edit another account's tracking row" do
    job = create_job_listing(user: other)
    resume = create_resume(user: other)
    entry = create_tracking(job: job, resume: resume, user: other, cover: create_cover_letter(user: other),
                            comparison: create_comparison(resume: resume, job: job, user: other))

    patch "/tracking/rowSave", params: { id: entry.id, changed_fields: { applied: true } }

    expect(response).to have_http_status(:not_found)
    expect(Tracking.find(entry.id).applied).to be(false)
  end
end
