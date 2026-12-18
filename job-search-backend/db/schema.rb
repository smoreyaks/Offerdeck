# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_10_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "api_usages", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "kind", null: false
    t.date "day", null: false
    t.integer "count", default: 0, null: false
    t.index ["user_id", "kind", "day"], name: "index_api_usages_on_user_id_and_kind_and_day", unique: true
  end

  create_table "comparisons", force: :cascade do |t|
    t.bigint "resume_id", null: false
    t.bigint "job_listing_id", null: false
    t.decimal "match_score", precision: 5, scale: 2, null: false
    t.text "resume_suggestions"
    t.datetime "comparison_datetime", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "user_id"
    t.index ["job_listing_id"], name: "index_comparisons_on_job_listing_id"
    t.index ["resume_id"], name: "index_comparisons_on_resume_id"
    t.index ["user_id"], name: "index_comparisons_on_user_id"
  end

  create_table "config", force: :cascade do |t|
    t.text "local_app_data", default: "~/.local/share/job-search-dashboard/resume", null: false
    t.text "delimiter", default: "@@@startdelim@@@", null: false
    t.text "compare_prompt"
    t.bigint "user_id"
    t.index ["user_id"], name: "index_config_on_user_id", unique: true
  end

  create_table "cover_table", force: :cascade do |t|
    t.text "file_name", null: false
    t.datetime "date_uploaded", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.text "version_note", default: "N/A"
    t.text "file_path", null: false
    t.datetime "archived_at"
    t.bigint "user_id"
    t.index ["user_id"], name: "index_cover_table_on_user_id"
  end

  create_table "invites", force: :cascade do |t|
    t.string "token_digest", null: false
    t.string "note"
    t.datetime "expires_at", null: false
    t.datetime "used_at"
    t.bigint "used_by_user_id"
    t.bigint "created_by_user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_by_user_id"], name: "index_invites_on_created_by_user_id"
    t.index ["token_digest"], name: "index_invites_on_token_digest", unique: true
    t.index ["used_by_user_id"], name: "index_invites_on_used_by_user_id"
  end

  create_table "job_listings", force: :cascade do |t|
    t.string "board_source", null: false
    t.text "company", null: false
    t.text "job_title", null: false
    t.text "location"
    t.date "job_posted_date", null: false
    t.string "employment_type", null: false
    t.string "remote_type", default: "on-site", null: false
    t.text "salary_range", default: "N/A", null: false
    t.text "hourly_rate", default: "N/A", null: false
    t.text "job_description", null: false
    t.text "url", null: false
    t.text "application_url", default: "N/A"
    t.text "posted_by", default: "N/A"
    t.text "poster_contact_number", default: "N/A"
    t.text "poster_email", default: "N/A"
    t.datetime "date_saved", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.string "status", default: "active", null: false
    t.integer "joe_status", default: 0, null: false
    t.datetime "archived_at"
    t.string "jsearch_job_id"
    t.datetime "job_offer_expires_at"
    t.string "jobs_api_job_id"
    t.bigint "user_id"
    t.index ["jobs_api_job_id"], name: "index_job_listings_on_jobs_api_job_id"
    t.index ["jsearch_job_id"], name: "index_job_listings_on_jsearch_job_id"
    t.index ["user_id"], name: "index_job_listings_on_user_id"
  end

  create_table "resumes", force: :cascade do |t|
    t.text "file_name", null: false
    t.datetime "date_uploaded", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.text "version_note", default: "N/A"
    t.text "file_path", null: false
    t.text "extracted_text"
    t.datetime "archived_at"
    t.bigint "user_id"
    t.index ["user_id"], name: "index_resumes_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "sign_in_events", force: :cascade do |t|
    t.bigint "user_id"
    t.string "email_address", null: false
    t.string "outcome", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["created_at"], name: "index_sign_in_events_on_created_at"
    t.index ["user_id"], name: "index_sign_in_events_on_user_id"
  end

  create_table "tracking", force: :cascade do |t|
    t.bigint "job_listing_id", null: false
    t.bigint "resume_id", null: false
    t.bigint "comparison_id", null: false
    t.bigint "cover_letter_id", null: false
    t.boolean "applied", default: false, null: false
    t.date "date_applied"
    t.boolean "response_received", default: false, null: false
    t.boolean "follow_up_needed", default: false, null: false
    t.date "interview_date"
    t.text "notes"
    t.date "next_follow_up_date"
    t.bigint "user_id"
    t.index ["comparison_id"], name: "index_tracking_on_comparison_id"
    t.index ["cover_letter_id"], name: "index_tracking_on_cover_letter_id"
    t.index ["job_listing_id"], name: "index_tracking_on_job_listing_id"
    t.index ["resume_id"], name: "index_tracking_on_resume_id"
    t.index ["user_id"], name: "index_tracking_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.boolean "admin", default: false, null: false
    t.integer "failed_login_attempts", default: 0, null: false
    t.datetime "locked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "api_usages", "users", on_delete: :cascade
  add_foreign_key "comparisons", "job_listings"
  add_foreign_key "comparisons", "resumes"
  add_foreign_key "comparisons", "users"
  add_foreign_key "config", "users"
  add_foreign_key "cover_table", "users"
  add_foreign_key "invites", "users", column: "created_by_user_id", on_delete: :nullify
  add_foreign_key "invites", "users", column: "used_by_user_id", on_delete: :nullify
  add_foreign_key "job_listings", "users"
  add_foreign_key "resumes", "users"
  add_foreign_key "sessions", "users", on_delete: :cascade
  add_foreign_key "sign_in_events", "users", on_delete: :nullify
  add_foreign_key "tracking", "comparisons"
  add_foreign_key "tracking", "cover_table", column: "cover_letter_id"
  add_foreign_key "tracking", "job_listings"
  add_foreign_key "tracking", "resumes"
  add_foreign_key "tracking", "users"
end
