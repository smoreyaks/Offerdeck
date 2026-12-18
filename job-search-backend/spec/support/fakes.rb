# In-memory fake adapters for use-case specs. Each fulfills a port contract so
# core logic can be tested without a database or external service.
module Fakes
  # Fulfills JobSourcePort. Returns canned results and records the last call.
  class JobSource
    include JobSourcePort

    attr_reader :last_args

    def initialize(results: [])
      @results = results
      @last_args = nil
    end

    def search(**args)
      @last_args = args
      @results
    end
  end

  # Fulfills JobDetailsSourcePort. Returns the canned details for each known id
  # (unknown ids are left out, like a job the source removed) and records calls.
  class JobDetailsSource
    include JobDetailsSourcePort

    attr_reader :requested_ids

    def initialize(details = {})
      @details = details
      @requested_ids = nil
    end

    def details(job_ids:)
      @requested_ids = job_ids
      @details.slice(*job_ids)
    end
  end

  # Fulfills JobListingRepositoryPort with an in-memory store.
  class JobListingRepository
    include JobListingRepositoryPort

    attr_reader :rows

    def initialize(existing = [])
      @rows = existing.dup
      @next_id = (@rows.map(&:id).compact.max || 0) + 1
    end

    def all
      @rows.reject(&:archived?)
    end

    def save_all(listings)
      listings.map do |listing|
        saved = listing.with(id: @next_id, date_saved: Time.current)
        @next_id += 1
        @rows << saved
        saved
      end
    end

    def find(id)
      @rows.find { |row| row.id == id.to_i } || raise(Errors::NotFound, "job listing #{id} not found")
    end

    def find_candidates(_listing)
      all
    end

    def refresh_all(listings)
      listings.filter_map do |entity|
        index = @rows.index { |row| row.id == entity.id }
        next if index.nil?

        @rows[index] = entity
        @rows[index]
      end
    end

    def set_joe_status(id:, joe_status:)
      index = @rows.index { |row| row.id == id }
      raise Errors::NotFound, "job listing #{id} not found" if index.nil?

      @rows[index] = @rows[index].with(joe_status: joe_status)
    end
  end

  # Fulfills JobExpirySourcePort. Returns the canned expiry for each known id
  # (unknown ids are left out, like a job the source dropped) and records calls.
  class JobExpirySource
    include JobExpirySourcePort

    attr_reader :requested_ids

    def initialize(expirations = {})
      @expirations = expirations
      @requested_ids = nil
    end

    def expirations(job_ids:)
      @requested_ids = job_ids
      @expirations.slice(*job_ids)
    end
  end

  # Fulfills ResumeRepositoryPort with an in-memory store.
  class ResumeRepository
    include ResumeRepositoryPort

    attr_reader :rows

    def initialize
      @rows = []
      @next_id = 1
    end

    def find(id)
      @rows.find { |row| row.id == id.to_i } || raise(Errors::NotFound, "document #{id} not found")
    end

    def all
      @rows.reject(&:archived?)
    end

    def create(file_name:, file_path:, version_note:, extracted_text: nil)
      entity = Domain::Resume.new(
        id: @next_id, file_name: file_name, file_path: file_path,
        version_note: version_note, extracted_text: extracted_text,
        date_uploaded: Time.current
      )
      @next_id += 1
      @rows << entity
      entity
    end
  end

  # Fulfills CoverLetterRepositoryPort with an in-memory store.
  class CoverLetterRepository
    include CoverLetterRepositoryPort

    attr_reader :rows

    def initialize
      @rows = []
      @next_id = 1
    end

    def find(id)
      @rows.find { |row| row.id == id.to_i } || raise(Errors::NotFound, "document #{id} not found")
    end

    def all
      @rows.reject(&:archived?)
    end

    def create(file_name:, file_path:, version_note:)
      entity = Domain::CoverLetter.new(
        id: @next_id, file_name: file_name, file_path: file_path,
        version_note: version_note, date_uploaded: Time.current
      )
      @next_id += 1
      @rows << entity
      entity
    end
  end

  # Fulfills ComparisonRepositoryPort with an in-memory store.
  class ComparisonRepository
    include ComparisonRepositoryPort

    attr_reader :rows

    def initialize
      @rows = []
      @next_id = 1
    end

    def create(resume_id:, job_listing_id:, match_score:, resume_suggestions:)
      entity = Domain::ComparisonResult.new(
        id: @next_id, resume_id: resume_id, job_listing_id: job_listing_id,
        match_score: match_score, resume_suggestions: resume_suggestions,
        comparison_datetime: Time.current
      )
      @next_id += 1
      @rows << entity
      entity
    end
  end

  # Fulfills TrackingRepositoryPort with an in-memory store.
  class TrackingRepository
    include TrackingRepositoryPort

    attr_reader :rows

    def initialize
      @rows = []
      @next_id = 1
    end

    def all
      @rows.sort_by(&:id).reverse
    end

    def find(id)
      @rows.find { |row| row.id == id } || raise(Errors::NotFound, "tracking #{id} not found")
    end

    def create(job_listing_id:, resume_id:, comparison_id:, cover_letter_id:)
      entity = Domain::TrackingEntry.new(
        id: @next_id, job_listing_id: job_listing_id, resume_id: resume_id,
        comparison_id: comparison_id, cover_letter_id: cover_letter_id
      )
      @next_id += 1
      @rows << entity
      entity
    end

    def update(id:, changed_fields:)
      index = @rows.index { |row| row.id == id }
      @rows[index] = @rows[index].with(**changed_fields)
      @rows[index]
    end

    def update_many(changes:)
      changes.map { |change| update(id: change[:id], changed_fields: change[:changed_fields]) }
    end
  end

  # Fulfills ConfigRepositoryPort with a single in-memory row.
  class ConfigRepository
    include ConfigRepositoryPort

    def initialize(delimiter: "@@@startdelim@@@", compare_prompt: "Score honestly.")
      @config = Domain::AppConfig.new(id: 1, delimiter: delimiter, compare_prompt: compare_prompt)
    end

    def current
      @config
    end

    def update(**fields)
      @config = @config.with(**fields)
    end
  end

  # Fulfills MatchAnalyzerPort. Returns a canned raw reply and records the prompt.
  class MatchAnalyzer
    include MatchAnalyzerPort

    attr_reader :last_prompt

    def initialize(raw:)
      @raw = raw
      @last_prompt = nil
    end

    def analyze(prompt:)
      @last_prompt = prompt
      @raw
    end
  end

  # Fulfills ResumeRewriterPort. Echoes a canned rewrite.
  class ResumeRewriter
    include ResumeRewriterPort

    def initialize(rewritten: "REWRITTEN")
      @rewritten = rewritten
    end

    def rewrite(resume_text:, instructions:)
      "#{@rewritten}: #{instructions}"
    end
  end

  # Fulfills FileStoragePort. Records writes, returns the relative file_path.
  class FileStorage
    include FileStoragePort

    attr_reader :stored

    def initialize
      @stored = []
    end

    def store(file_name:, bytes:)
      @stored << { file_name: file_name, bytes: bytes }
      file_name
    end

    def read(file_path:)
      entry = @stored.find { |s| s[:file_name] == file_path }
      raise Errors::NotFound, "#{file_path} is no longer on disk" if entry.nil?

      entry[:bytes]
    end
  end

  # Fulfills UnitOfWorkPort. Just yields (no real transaction).
  class UnitOfWork
    include UnitOfWorkPort

    def transaction
      yield
    end
  end

  # Fulfills UserRepositoryPort in memory. Passwords are kept in plain text,
  # which is fine for a fake: hashing is the real adapter's job.
  class UserRepository
    include UserRepositoryPort

    attr_reader :passwords

    def initialize
      @users = {}
      @passwords = {}
      @reset_tokens = {}
      @next_id = 1
    end

    def add(email_address:, password:, **attrs)
      user = Domain::User.new(id: @next_id, email_address: email_address, created_at: Time.current, **attrs)
      @next_id += 1
      @users[user.id] = user
      @passwords[user.id] = password
      user
    end

    def find(id)
      @users[id.to_i] || raise(Errors::NotFound, "account #{id} not found")
    end

    def find_by_email(email_address)
      @users.values.find { |user| user.email_address == email_address.to_s.strip.downcase }
    end

    def all = @users.values

    def check_credentials(email_address:, password:)
      user = find_by_email(email_address)
      { user: user, password_ok: !user.nil? && @passwords[user.id] == password }
    end

    def create(email_address:, password:)
      raise Errors::ValidationFailed, "Email address has already been taken" if find_by_email(email_address)

      add(email_address: email_address.to_s.strip.downcase, password: password)
    end

    def record_failed_login(id:, lock_after:)
      user = find(id)
      count = user.failed_login_attempts + 1
      locked_at = user.locked_at || (count >= lock_after ? Time.current : nil)
      @users[user.id] = user.with(failed_login_attempts: count, locked_at: locked_at)
    end

    def reset_failed_logins(id:)
      @users[id] = find(id).with(failed_login_attempts: 0)
    end

    def unlock(id:)
      @users[id.to_i] = find(id).with(failed_login_attempts: 0, locked_at: nil)
    end

    def password_reset_token(id:)
      token = "reset-#{id}-#{@reset_tokens.size + 1}"
      @reset_tokens[token] = id
      token
    end

    def find_by_password_reset_token(token)
      id = @reset_tokens[token]
      id && find(id)
    end

    def update_password(id:, password:)
      @passwords[id] = password
      @reset_tokens.delete_if { |_, user_id| user_id == id }
      find(id)
    end
  end

  # Fulfills SessionRepositoryPort in memory.
  class SessionRepository
    include SessionRepositoryPort

    attr_reader :rows

    def initialize
      @rows = {}
      @next_id = 1
    end

    def create(user_id:, ip_address:, user_agent:, created_at: Time.current)
      session = Domain::Session.new(id: @next_id, user_id: user_id, ip_address: ip_address,
                                    user_agent: user_agent, created_at: created_at)
      @next_id += 1
      @rows[session.id] = session
    end

    def find(id) = @rows[id.to_i]
    def delete(id) = @rows.delete(id.to_i)
    def delete_all_for_user(user_id) = @rows.delete_if { |_, session| session.user_id == user_id }
    def for_user(user_id) = @rows.values.select { |session| session.user_id == user_id }
  end

  # Fulfills InviteRepositoryPort in memory.
  class InviteRepository
    include InviteRepositoryPort

    attr_reader :rows

    def initialize
      @rows = []
      @digests = {}
      @next_id = 1
    end

    def create(token_digest:, expires_at:, note:, created_by_user_id:)
      invite = Domain::Invite.new(id: @next_id, note: note, expires_at: expires_at, created_at: Time.current)
      @next_id += 1
      @rows << invite
      @digests[token_digest] = invite.id
      invite
    end

    def find_by_digest(token_digest)
      id = @digests[token_digest]
      id && @rows.find { |invite| invite.id == id }
    end

    def mark_used(id:, user_id:)
      index = @rows.index { |invite| invite.id == id && !invite.used? }
      return false if index.nil?

      @rows[index] = @rows[index].with(used_at: Time.current, used_by_user_id: user_id)
      true
    end

    def all = @rows.reverse
  end

  # Fulfills SignInLogPort in memory.
  class SignInLog
    include SignInLogPort

    attr_reader :events

    def initialize
      @events = []
    end

    def record(email_address:, outcome:, user_id:, ip_address:, user_agent:)
      @events << { email_address: email_address, outcome: outcome, user_id: user_id,
                   ip_address: ip_address, user_agent: user_agent }
    end

    def recent(limit:) = @events.last(limit).reverse
  end

  # Fulfills UsageMeterPort with an in-memory count per kind.
  class UsageMeter
    include UsageMeterPort

    attr_reader :counts

    def initialize(counts = {})
      @counts = Hash.new(0).merge(counts)
    end

    def consume(kind:, limit:)
      return false if @counts[kind.to_s] >= limit

      @counts[kind.to_s] += 1
      true
    end
  end

  # Fulfills PasswordResetNotifierPort by recording what would be sent.
  class PasswordResetNotifier
    include PasswordResetNotifierPort

    attr_reader :sent

    def initialize
      @sent = []
    end

    def send_reset(email_address:, token:)
      @sent << { email_address: email_address, token: token }
    end
  end
end
