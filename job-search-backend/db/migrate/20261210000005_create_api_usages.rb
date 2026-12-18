# Per-account daily counts of the metered calls (searches, Compare, refresh),
# so one account can't spend the shared JSearch, Jobs API and Gemini quotas.
# Kept in the database rather than the cache so counts survive restarts and
# deploys. The unique index makes the atomic upsert in ApiUsageDatabaseAdapter
# safe under concurrent requests.
class CreateApiUsages < ActiveRecord::Migration[8.1]
  def change
    create_table :api_usages do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.string :kind, null: false
      t.date :day, null: false
      t.integer :count, null: false, default: 0
    end
    add_index :api_usages, %i[user_id kind day], unique: true
  end
end
