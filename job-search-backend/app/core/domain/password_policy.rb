module Domain
  # Password rules for sign-up and password reset (Login plan: minimum
  # password length, 12 characters). bcrypt only reads the first 72 bytes, so
  # longer passwords are rejected rather than silently truncated.
  module PasswordPolicy
    MIN_LENGTH = 12
    MAX_BYTES = 72

    def self.validate!(password)
      password = password.to_s
      if password.length < MIN_LENGTH
        raise Errors::ValidationFailed, "Passwords must be at least #{MIN_LENGTH} characters"
      end
      return unless password.bytesize > MAX_BYTES

      raise Errors::ValidationFailed, "Passwords can be at most #{MAX_BYTES} bytes"
    end
  end
end
