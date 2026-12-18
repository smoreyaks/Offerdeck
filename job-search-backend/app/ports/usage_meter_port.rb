module UsageMeterPort
  # Counts one use of a metered call for the current account today, unless
  # that would go over limit. Atomic, so concurrent requests can't both slip
  # under the limit. Returns true if the call may go ahead, false if the
  # account has used up today's allowance.
  def consume(kind:, limit:)
    raise NotImplementedError, "#{self.class}#consume not implemented"
  end
end
