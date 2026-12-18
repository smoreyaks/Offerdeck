require "tmpdir"

# Uploaded PDFs go under FILE_STORAGE_ROOT. Point it at a throwaway folder for
# the whole run, so tests never write into the real storage folder.
RSpec.configure do |config|
  config.before(:suite) do
    ENV["FILE_STORAGE_ROOT"] = Dir.mktmpdir("offerdeck-test-files")
  end

  config.after(:suite) do
    FileUtils.rm_rf(ENV.fetch("FILE_STORAGE_ROOT"))
  end
end
