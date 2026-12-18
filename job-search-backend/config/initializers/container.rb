# Composition root. The one place that knows which concrete adapter fulfills
# each port and builds every use case with its dependencies. Controllers ask the
# container for a use case and never instantiate adapters themselves.
#
# Objects are stateless, so each accessor builds a fresh instance (cheap and
# reload-safe in development). Constants are referenced inside method bodies so
# they resolve via autoload at call time, not at boot.
#
# Everything that reads or writes an account's own data takes user_id: and is
# built with repositories scoped to that account (Login plan step 4: private
# data). The account always comes from the session, never from the request.
module Container
  class << self
    # --- account-scoped adapters ---
    def job_listings_repository(user_id:)  = JobListingDatabaseAdapter.new(user_id: user_id)
    def resumes_repository(user_id:)       = ResumeDatabaseAdapter.new(user_id: user_id)
    def cover_letters_repository(user_id:) = CoverLetterDatabaseAdapter.new(user_id: user_id)
    def comparisons_repository(user_id:)   = ComparisonDatabaseAdapter.new(user_id: user_id)
    def tracking_repository(user_id:)      = TrackingDatabaseAdapter.new(user_id: user_id)
    def config_repository(user_id:)        = ConfigDatabaseAdapter.new(user_id: user_id)
    def file_storage(user_id:)             = LocalDiskStorageAdapter.new(user_id: user_id)
    def usage_meter(user_id:)              = ApiUsageDatabaseAdapter.new(user_id: user_id)

    # --- shared adapters ---
    def unit_of_work         = ActiveRecordTransactionAdapter.new
    def users_repository     = UserDatabaseAdapter.new
    def sessions_repository  = SessionDatabaseAdapter.new
    def invites_repository   = InviteDatabaseAdapter.new
    def sign_in_log          = SignInLogDatabaseAdapter.new
    def password_reset_notifier = PasswordResetMailerAdapter.new
    def usage_limits         = Domain::UsageLimits.from_env

    # --- external adapters ---
    def job_source     = JSearchAdapter.new
    def job_expiry_source = JSearchAdapter.new
    def jobs_api       = JobsApiAdapter.new
    def match_analyzer = GeminiMatchAnalyzerAdapter.new
    def resume_rewriter = GeminiResumeRewriterAdapter.new

    # The Search page's API selector: source name => JobSourcePort.
    def job_sources = { "jsearch" => job_source, "jobs_api" => jobs_api }

    # --- sign-in, sessions and sign-up ---
    def sign_in
      UseCases::SignIn.new(
        users: users_repository, sessions: sessions_repository, sign_in_log: sign_in_log, unit_of_work: unit_of_work
      )
    end

    def resolve_session
      UseCases::ResolveSession.new(sessions: sessions_repository, users: users_repository)
    end

    def sign_out
      UseCases::SignOut.new(sessions: sessions_repository)
    end

    def sign_up
      UseCases::SignUp.new(
        invites: invites_repository, users: users_repository, sessions: sessions_repository,
        sign_in_log: sign_in_log, unit_of_work: unit_of_work
      )
    end

    def request_password_reset
      UseCases::RequestPasswordReset.new(users: users_repository, notifier: password_reset_notifier)
    end

    def reset_password
      UseCases::ResetPassword.new(users: users_repository, sessions: sessions_repository, unit_of_work: unit_of_work)
    end

    # --- admin page ---
    def create_invite       = UseCases::CreateInvite.new(invites: invites_repository)
    def list_invites        = UseCases::ListInvites.new(invites: invites_repository)
    def list_users          = UseCases::ListUsers.new(users: users_repository)
    def unlock_user         = UseCases::UnlockUser.new(users: users_repository)
    def list_sign_in_events = UseCases::ListSignInEvents.new(sign_in_log: sign_in_log)

    # --- account use cases ---
    def search_jobs(user_id:)
      UseCases::SearchJobs.new(job_sources: job_sources, usage_meter: usage_meter(user_id: user_id), limits: usage_limits)
    end

    def save_job_listings(user_id:)
      UseCases::SaveJobListings.new(repository: job_listings_repository(user_id: user_id), details_source: jobs_api)
    end

    def list_job_listings(user_id:)
      UseCases::ListJobListings.new(repository: job_listings_repository(user_id: user_id))
    end

    def refresh_listings(user_id:)
      UseCases::RefreshListings.new(
        repository: job_listings_repository(user_id: user_id), expiry_source: job_expiry_source,
        jobs_api_expiry_source: jobs_api, usage_meter: usage_meter(user_id: user_id), limits: usage_limits
      )
    end

    def list_resumes(user_id:)
      UseCases::ListResumes.new(repository: resumes_repository(user_id: user_id))
    end

    def list_cover_letters(user_id:)
      UseCases::ListCoverLetters.new(repository: cover_letters_repository(user_id: user_id))
    end

    def upload_resume(user_id:)
      UseCases::UploadResume.new(resumes: resumes_repository(user_id: user_id), file_storage: file_storage(user_id: user_id))
    end

    def upload_cover_letter(user_id:)
      UseCases::UploadCoverLetter.new(
        cover_letters: cover_letters_repository(user_id: user_id), file_storage: file_storage(user_id: user_id)
      )
    end

    def read_resume_file(user_id:)
      UseCases::ReadDocumentFile.new(documents: resumes_repository(user_id: user_id), file_storage: file_storage(user_id: user_id))
    end

    def read_cover_letter_file(user_id:)
      UseCases::ReadDocumentFile.new(
        documents: cover_letters_repository(user_id: user_id), file_storage: file_storage(user_id: user_id)
      )
    end

    def compare_resume_to_job(user_id:)
      UseCases::CompareResumeToJob.new(
        analyzer: match_analyzer, config: config_repository(user_id: user_id),
        usage_meter: usage_meter(user_id: user_id), limits: usage_limits
      )
    end

    def modify_resume
      UseCases::ModifyResume.new(rewriter: resume_rewriter)
    end

    def save_application(user_id:)
      UseCases::SaveApplication.new(
        comparisons: comparisons_repository(user_id: user_id), tracking: tracking_repository(user_id: user_id),
        unit_of_work: unit_of_work, resumes: resumes_repository(user_id: user_id),
        job_listings: job_listings_repository(user_id: user_id), cover_letters: cover_letters_repository(user_id: user_id)
      )
    end

    def list_tracking_entries(user_id:)
      UseCases::ListTrackingEntries.new(repository: tracking_repository(user_id: user_id))
    end

    def update_tracking_entry(user_id:)
      UseCases::UpdateTrackingEntry.new(
        repository: tracking_repository(user_id: user_id), job_listings: job_listings_repository(user_id: user_id),
        unit_of_work: unit_of_work
      )
    end

    def bulk_update_tracking_entries(user_id:)
      UseCases::BulkUpdateTrackingEntries.new(
        repository: tracking_repository(user_id: user_id), job_listings: job_listings_repository(user_id: user_id),
        unit_of_work: unit_of_work
      )
    end

    def get_config(user_id:)
      UseCases::GetConfig.new(repository: config_repository(user_id: user_id))
    end

    def update_config(user_id:)
      UseCases::UpdateConfig.new(repository: config_repository(user_id: user_id))
    end
  end
end
