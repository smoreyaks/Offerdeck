# Accounts for the login (PRD Login plan, 9 Dec). Follows the Rails 8
# authentication generator's users table, plus the agreed lockout and admin
# fields. Email addresses are normalised to lower case in the model, so the
# plain unique index is enough.
class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email_address, null: false
      t.string :password_digest, null: false
      # Set once, directly in the database (bin/rails offerdeck:make_admin);
      # nothing in the app can grant it.
      t.boolean :admin, null: false, default: false
      # Lockout after 10 failed logins; only the admin page clears it.
      t.integer :failed_login_attempts, null: false, default: 0
      t.datetime :locked_at

      t.timestamps
    end
    add_index :users, :email_address, unique: true
  end
end
