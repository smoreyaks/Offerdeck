require "digest"
require "securerandom"

module Domain
  # A one-time invite link. Only the token's SHA-256 digest is stored; the raw
  # token exists once, in the link the admin copies when the invite is created.
  Invite = Data.define(:id, :note, :expires_at, :used_at, :used_by_user_id, :created_at)

  class Invite
    # Unused invites expire after 2 weeks (Login plan: sign-up).
    LIFETIME = 14 * 24 * 60 * 60

    def initialize(expires_at:, id: nil, note: nil, used_at: nil, used_by_user_id: nil, created_at: nil)
      super
    end

    def self.generate_token = SecureRandom.urlsafe_base64(32)
    def self.digest(token) = Digest::SHA256.hexdigest(token.to_s)

    def used? = !used_at.nil?
    def expired?(now) = !used? && now >= expires_at

    def status(now)
      return "used" if used?
      return "expired" if expired?(now)

      "open"
    end
  end
end
