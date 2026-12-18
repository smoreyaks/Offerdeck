# Sign-in logging: every sign-in and failed attempt, so odd activity can be
# spotted on the admin page. user_id is null when the email matched no account.
class CreateSignInEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :sign_in_events do |t|
      t.references :user, foreign_key: { on_delete: :nullify }
      t.string :email_address, null: false
      t.string :outcome, null: false
      t.string :ip_address
      t.string :user_agent
      t.datetime :created_at, null: false, default: -> { "CURRENT_TIMESTAMP" }
    end
    add_index :sign_in_events, :created_at
  end
end
