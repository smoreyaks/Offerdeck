module UseCases
  # Save config (PATCH /config/saveAll): updates any subset of the account's
  # config fields sent together in one body (Gemini delimiter, Compare prompt).
  # The PDF folder is no longer editable here: the server sets it, per account.
  class UpdateConfig
    ALLOWED_FIELDS = %i[delimiter compare_prompt].freeze

    def initialize(repository:)
      @repository = repository
    end

    def call(**fields)
      allowed = fields.transform_keys(&:to_sym).slice(*ALLOWED_FIELDS)
      raise Errors::ValidationFailed, "no config fields provided" if allowed.empty?

      if allowed.key?(:delimiter) && allowed[:delimiter].to_s.strip.empty?
        raise Errors::ValidationFailed, "delimiter cannot be blank"
      end

      @repository.update(**allowed)
    end
  end
end
