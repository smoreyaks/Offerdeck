# Used only inside SessionDatabaseAdapter. One row per signed-in device.
class Session < ApplicationRecord
  belongs_to :user
end
