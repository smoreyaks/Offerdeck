require "rails_helper"

RSpec.describe UseCases::SaveApplication do
  subject(:use_case) { build(unit_of_work: Fakes::UnitOfWork.new) }

  let(:comparisons) { Fakes::ComparisonRepository.new }
  let(:tracking)    { Fakes::TrackingRepository.new }
  let(:resumes)     { Fakes::ResumeRepository.new }
  let(:covers)      { Fakes::CoverLetterRepository.new }
  let(:jobs) do
    Fakes::JobListingRepository.new([
      Domain::JobListing.new(id: 2, board_source: "seek", company: "Acme", job_title: "Dev",
                             job_posted_date: Date.new(2026, 10, 1), employment_type: "full-time",
                             job_description: "d", url: "https://x/2")
    ])
  end
  let!(:resume) { resumes.create(file_name: "cv.pdf", file_path: "cv.pdf", version_note: "v1") }
  let!(:cover)  { covers.create(file_name: "cl.pdf", file_path: "cl.pdf", version_note: "v1") }

  def build(unit_of_work:)
    described_class.new(comparisons: comparisons, tracking: tracking, unit_of_work: unit_of_work,
                        resumes: resumes, job_listings: jobs, cover_letters: covers)
  end

  def save(**overrides)
    use_case.call(**{ resume_id: resume.id, job_listing_id: 2, cover_letter_id: cover.id,
                      match_score: 82, resume_suggestions: "gaps here" }.merge(overrides))
  end

  it "writes a comparison and a tracking row linked by comparison_id" do
    result = save

    expect(comparisons.rows.size).to eq(1)
    expect(tracking.rows.size).to eq(1)

    expect(result[:comparison]).to be_a(Domain::ComparisonResult)
    expect(result[:tracking]).to be_a(Domain::TrackingEntry)
    expect(result[:tracking].comparison_id).to eq(result[:comparison].id)
    expect(result[:tracking].cover_letter_id).to eq(cover.id)
  end

  it "runs inside the unit of work" do
    uow = instance_spy(Fakes::UnitOfWork)
    allow(uow).to receive(:transaction).and_yield
    build(unit_of_work: uow).call(resume_id: resume.id, job_listing_id: 2, cover_letter_id: cover.id,
                                  match_score: 50, resume_suggestions: "x")

    expect(uow).to have_received(:transaction)
  end

  # The repositories are scoped to the signed-in account, so an id that isn't
  # in them is someone else's (or doesn't exist): nothing is written.
  it "refuses a resume, job or cover letter the account doesn't own" do
    expect { save(resume_id: 999) }.to raise_error(Errors::NotFound)
    expect { save(job_listing_id: 999) }.to raise_error(Errors::NotFound)
    expect { save(cover_letter_id: 999) }.to raise_error(Errors::NotFound)
    expect(comparisons.rows).to be_empty
    expect(tracking.rows).to be_empty
  end
end
