module UseCases
  # Shared by the use cases that spend the shared JSearch, Jobs API and Gemini
  # quotas: counts one use against the account's daily allowance and raises
  # Errors::RateLimited when it's used up. Without a meter (unit tests, rake
  # tasks) the call isn't counted.
  module Metered
    private

    def meter!(kind)
      return if @usage_meter.nil?
      return if @usage_meter.consume(kind: kind, limit: @limits.for(kind))

      raise Errors::RateLimited, @limits.message(kind)
    end
  end
end
