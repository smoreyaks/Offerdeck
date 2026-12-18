module ConfigRepositoryPort
  # Returns the current account's config entity, creating it with the
  # defaults on first use.
  def current
    raise NotImplementedError, "#{self.class}#current not implemented"
  end

  # Updates config fields and returns the updated entity.
  # Accepts any combination of: delimiter:, compare_prompt:
  def update(**fields)
    raise NotImplementedError, "#{self.class}#update not implemented"
  end
end
