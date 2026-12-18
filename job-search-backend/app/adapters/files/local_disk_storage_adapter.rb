require "fileutils"

# Implements FileStoragePort by writing to a real folder on disk. Each account
# gets its own subfolder, user_<id>, under a root the server sets
# (FILE_STORAGE_ROOT); no user can choose where files go. Returns the
# file_path stored in the database, which is just the file name.
class LocalDiskStorageAdapter
  include FileStoragePort

  DEFAULT_ROOT = "~/.local/share/job-search-dashboard".freeze

  def self.root = File.expand_path(ENV.fetch("FILE_STORAGE_ROOT", DEFAULT_ROOT))

  def initialize(user_id:, root: self.class.root)
    @directory = File.join(File.expand_path(root), "user_#{Integer(user_id)}")
  end

  attr_reader :directory

  def store(file_name:, bytes:)
    FileUtils.mkdir_p(@directory)
    file_name = File.basename(file_name)
    File.binwrite(File.join(@directory, file_name), bytes)
    file_name
  rescue SystemCallError => e
    raise Errors::ValidationFailed,
          "Can't save to the file storage folder (#{e.class.name.demodulize}). Check FILE_STORAGE_ROOT on the server."
  end

  def read(file_path:)
    # file_path is only ever a bare file name; basename keeps a bad row from
    # reading outside the account's folder.
    path = File.join(@directory, File.basename(file_path.to_s))
    raise Errors::NotFound, "The PDF #{File.basename(path)} is no longer in storage." unless File.file?(path)

    File.binread(path)
  end
end
