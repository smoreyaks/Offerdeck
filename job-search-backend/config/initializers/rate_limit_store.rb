# Where Rails' rate_limit keeps its counts for the sign-in, sign-up and
# password reset routes (per IP, a few minutes at a time).
#
# The app has no shared cache in production yet (PRD open problem: hosting), and
# the development and test caches don't count anything, so these limits use
# their own in-memory store. It's shared by every thread in one Puma process.
# With several Puma workers or servers each keeps its own count, and counts
# reset on restart. The per-account lockout and the daily API limits are in
# the database and don't depend on this.
RATE_LIMIT_STORE = ActiveSupport::Cache::MemoryStore.new(size: 8.megabytes)
