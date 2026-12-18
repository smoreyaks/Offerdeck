# Used only inside ApiUsageDatabaseAdapter.
class ApiUsage < ApplicationRecord
  belongs_to :user
end
