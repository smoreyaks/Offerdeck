# Used only inside SignInLogDatabaseAdapter.
class SignInEvent < ApplicationRecord
  belongs_to :user, optional: true
end
