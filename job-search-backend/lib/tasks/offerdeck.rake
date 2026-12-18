# Server-side account tasks. They run on the server only, never through the
# app, which is what keeps the admin flag out of reach of the web.
#
# First-time setup on a server:
#   bin/rails offerdeck:invite NOTE="Ben"                  # prints a sign-up link
#   (sign up with that link)
#   bin/rails offerdeck:make_admin EMAIL=you@example.com
#   bin/rails offerdeck:claim_existing_data EMAIL=you@example.com
namespace :offerdeck do
  desc "Create a one-time invite and print its sign-up link (NOTE= optional)"
  task invite: :environment do
    result = Container.create_invite.call(created_by_user_id: nil, note: ENV["NOTE"])
    origin = ENV.fetch("ANGULAR_ORIGIN", "http://localhost:4200").chomp("/")
    puts "Invite link (works once, expires #{result[:invite].expires_at.to_date}):"
    puts "#{origin}/signup?#{URI.encode_www_form(invite: result[:token])}"
  end

  desc "Give an account the admin flag (EMAIL=)"
  task make_admin: :environment do
    user = User.find_by!(email_address: ENV.fetch("EMAIL").strip.downcase)
    user.update_columns(admin: true, updated_at: Time.current)
    puts "#{user.email_address} is now the admin."
  end

  desc "Assign data saved before accounts existed to one account (EMAIL=), and copy its PDFs into that account's folder"
  task claim_existing_data: :environment do
    user = User.find_by!(email_address: ENV.fetch("EMAIL").strip.downcase)

    ActiveRecord::Base.transaction do
      [JobListing, Resume, CoverLetter, Comparison, Tracking].each do |model|
        count = model.where(user_id: nil).update_all(user_id: user.id)
        puts "#{model.table_name}: #{count} rows assigned"
      end

      # The old single config row's Compare prompt and delimiter carry over. If
      # the account already made its own row (it does on first app load), the
      # old values are copied into it instead.
      orphan = Config.where(user_id: nil).order(:id).first
      @old_folder = orphan&.local_app_data
      if orphan
        own = Config.find_by(user_id: user.id)
        if own
          own.update_columns(delimiter: orphan.delimiter, compare_prompt: orphan.compare_prompt)
        else
          orphan.update_columns(user_id: user.id)
        end
        puts "config: the existing Compare settings now belong to #{user.email_address}"
      end
    end

    # PDFs used to live in the folder set in Config. Copy (not move) the ones
    # this account's rows point at into its own folder; the originals stay put.
    old_folder = File.expand_path(@old_folder || "~/.local/share/job-search-dashboard/resume")
    storage = LocalDiskStorageAdapter.new(user_id: user.id)
    FileUtils.mkdir_p(storage.directory)
    names = (Resume.where(user_id: user.id).pluck(:file_path) + CoverLetter.where(user_id: user.id).pluck(:file_path)).uniq
    copied = names.count do |name|
      source = File.join(old_folder, File.basename(name))
      target = File.join(storage.directory, File.basename(name))
      next false unless File.file?(source) && !File.exist?(target)

      FileUtils.cp(source, target)
      true
    end
    missing = names.count { |name| !File.file?(File.join(storage.directory, File.basename(name))) }
    puts "PDFs: #{copied} copied from #{old_folder} to #{storage.directory}, #{missing} not found"
  end
end
