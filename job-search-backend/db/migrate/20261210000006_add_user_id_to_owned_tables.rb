# Private data (Login plan step 4): every row belongs to one account. The
# column is nullable so existing rows survive the migration; they stay hidden
# (every query filters by user) until bin/rails offerdeck:claim_existing_data
# assigns them to an account. Once claimed, a later migration can make it
# NOT NULL.
class AddUserIdToOwnedTables < ActiveRecord::Migration[8.1]
  TABLES = %i[job_listings resumes cover_table comparisons tracking].freeze

  def change
    TABLES.each do |table|
      add_reference table, :user, foreign_key: true, index: true
    end

    # One config row per account, created on first use.
    add_reference :config, :user, foreign_key: true, index: { unique: true }
  end
end
