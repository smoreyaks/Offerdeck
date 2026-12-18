module Domain
  # Plain-Ruby app config entity: one row per account, holding the Gemini
  # response delimiter and the Compare prompt instructions. The PDF folder is
  # no longer part of it: with several accounts it's set by the server
  # (FILE_STORAGE_ROOT), since a folder any user could pick would let them
  # write anywhere the server can.
  AppConfig = Data.define(:id, :delimiter, :compare_prompt)

  class AppConfig
    # A new account's starting Compare instructions, so its first Compare
    # isn't sent to Gemini with no scoring guidance. Editable in Config.
    DEFAULT_COMPARE_PROMPT = "Score how well the resume matches the job from 0 to 100, weighing skills, " \
                             "location fit and employment-type fit. Then write 2-3 sentences of honest gap " \
                             "analysis naming any missing skills or dealbreakers.".freeze

    def initialize(delimiter:, id: nil, compare_prompt: nil)
      super
    end
  end
end
