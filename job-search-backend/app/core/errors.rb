# Shared core error types. Core and use cases raise these; one place (the
# controllers' base class) maps them to HTTP status. Adapters translate
# external failures into ExternalServiceFailed.
module Errors
  class Base < StandardError; end

  class NotFound < Base; end
  class ValidationFailed < Base; end
  class ExternalServiceFailed < Base; end
  # Wrong email or password, or no valid session. The message never says which.
  class Unauthenticated < Base; end
  # The right password for an account locked after too many failed sign-ins.
  class AccountLocked < Base; end
  # An account has used up today's allowance of a metered call.
  class RateLimited < Base; end
end
