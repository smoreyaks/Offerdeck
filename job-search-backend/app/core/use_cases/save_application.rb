module UseCases
  # The real write behind Save All: commits the Compare result and a tracking
  # row together in one all-or-nothing transaction (so a failed tracking write
  # can't leave an orphaned comparisons row). Returns both new entities.
  #
  # The resume, job and cover letter must all belong to the signed-in account:
  # each is looked up through its account-scoped repository first, so an id
  # from someone else's data fails as not found instead of being linked.
  class SaveApplication
    def initialize(comparisons:, tracking:, unit_of_work:, resumes:, job_listings:, cover_letters:)
      @comparisons = comparisons
      @tracking = tracking
      @unit_of_work = unit_of_work
      @resumes = resumes
      @job_listings = job_listings
      @cover_letters = cover_letters
    end

    def call(resume_id:, job_listing_id:, cover_letter_id:, match_score:, resume_suggestions:)
      @resumes.find(resume_id)
      @job_listings.find(job_listing_id)
      @cover_letters.find(cover_letter_id)

      @unit_of_work.transaction do
        comparison = @comparisons.create(
          resume_id: resume_id,
          job_listing_id: job_listing_id,
          match_score: match_score,
          resume_suggestions: resume_suggestions
        )

        tracking = @tracking.create(
          job_listing_id: job_listing_id,
          resume_id: resume_id,
          comparison_id: comparison.id,
          cover_letter_id: cover_letter_id
        )

        { comparison: comparison, tracking: tracking }
      end
    end
  end
end
