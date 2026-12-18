module Domain
  # Each account's daily allowance of the metered calls that spend the shared
  # JSearch, Jobs API and Gemini quotas. The numbers aren't agreed yet (PRD
  # open problem: API quota and rate limits), so they're set per deployment
  # through environment variables; the defaults are the top of the ranges
  # floated on 9 Dec.
  UsageLimits = Data.define(:searches, :compares, :refreshes)

  class UsageLimits
    LABELS = { "search" => "searches", "compare" => "Compare runs", "refresh" => "Tracking refreshes" }.freeze

    def self.from_env(env = ENV)
      new(
        searches: Integer(env.fetch("DAILY_SEARCH_LIMIT", 10)),
        compares: Integer(env.fetch("DAILY_COMPARE_LIMIT", 20)),
        refreshes: Integer(env.fetch("DAILY_REFRESH_LIMIT", 3))
      )
    end

    def for(kind)
      { "search" => searches, "compare" => compares, "refresh" => refreshes }.fetch(kind.to_s)
    end

    def message(kind)
      "you've reached today's limit of #{self.for(kind)} #{LABELS.fetch(kind.to_s)}. It resets at midnight"
    end
  end
end
