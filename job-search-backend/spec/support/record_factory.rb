# Helpers that seed real DB rows (via the database adapters). Rows belong to
# test_user unless a user: is given, matching how the app scopes every row to
# the signed-in account.
module RecordFactory
  TEST_PASSWORD = "correct horse battery".freeze

  def create_user(email_address: "user#{SecureRandom.hex(4)}@example.com", password: TEST_PASSWORD, **attrs)
    User.create!(email_address: email_address, password: password, **attrs)
  end

  def test_user
    @test_user ||= create_user(email_address: "ben@example.com")
  end

  def create_job_listing(user: test_user, **overrides)
    JobListingDatabaseAdapter.new(user_id: user.id).save_all([
      Domain::JobListing.new(**{
        board_source: "seek", company: "Acme", job_title: "Ruby Dev",
        job_posted_date: Date.new(2026, 10, 1), employment_type: "full-time",
        job_description: "d", url: "https://seek.com/1"
      }.merge(overrides))
    ]).first
  end

  def create_resume(user: test_user, **overrides)
    ResumeDatabaseAdapter.new(user_id: user.id).create(**{
      file_name: "cv.pdf", file_path: "cv.pdf", version_note: "v1"
    }.merge(overrides))
  end

  def create_cover_letter(user: test_user, **overrides)
    CoverLetterDatabaseAdapter.new(user_id: user.id).create(**{
      file_name: "cl.pdf", file_path: "cl.pdf", version_note: "v1"
    }.merge(overrides))
  end

  def create_comparison(resume:, job:, user: test_user)
    ComparisonDatabaseAdapter.new(user_id: user.id).create(
      resume_id: resume.id, job_listing_id: job.id, match_score: 80, resume_suggestions: "ok"
    )
  end

  def create_tracking(job:, resume:, comparison:, cover:, user: test_user)
    TrackingDatabaseAdapter.new(user_id: user.id).create(
      job_listing_id: job.id, resume_id: resume.id,
      comparison_id: comparison.id, cover_letter_id: cover.id
    )
  end

  def seed_config(user: test_user, **overrides)
    Config.create!(**{ user_id: user.id, delimiter: "@@@startdelim@@@" }.merge(overrides))
  end
end

RSpec.configure do |config|
  config.include RecordFactory
end
