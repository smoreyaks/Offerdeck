# One row per signed-in device (Rails 8 generator shape). The signed cookie
# holds only this row's id. One active session per account is enforced in
# UseCases::SignIn, which deletes a user's older rows before creating a new one.
class CreateSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.string :ip_address
      t.string :user_agent

      t.timestamps
    end
  end
end
