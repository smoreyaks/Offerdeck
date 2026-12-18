# One-time invite links (invite-only sign-up). Only a SHA-256 digest of each
# token is stored, so a leaked database can't be used to sign up; the link
# itself is shown to the admin once, when the invite is created.
class CreateInvites < ActiveRecord::Migration[8.1]
  def change
    create_table :invites do |t|
      t.string :token_digest, null: false
      t.string :note
      t.datetime :expires_at, null: false
      t.datetime :used_at
      t.references :used_by_user, foreign_key: { to_table: :users, on_delete: :nullify }
      t.references :created_by_user, foreign_key: { to_table: :users, on_delete: :nullify }

      t.timestamps
    end
    add_index :invites, :token_digest, unique: true
  end
end
