# Used only inside InviteDatabaseAdapter.
class Invite < ApplicationRecord
  belongs_to :used_by_user, class_name: "User", optional: true
  belongs_to :created_by_user, class_name: "User", optional: true
end
