module Domain
  # Lockout after 10 failed logins (Login plan, 9 Dec). A locked account stays
  # locked until the admin unlocks it on the admin page; there's no timeout.
  module LockoutPolicy
    MAX_FAILED_ATTEMPTS = 10
  end
end
