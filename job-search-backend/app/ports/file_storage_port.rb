module FileStoragePort
  # Writes the given bytes under file_name in the current account's own folder
  # and returns the stored file_path (relative to that folder). Rails owns the
  # files on disk; Angular never touches the filesystem.
  def store(file_name:, bytes:)
    raise NotImplementedError, "#{self.class}#store not implemented"
  end

  # Returns the bytes of a file stored earlier in the current account's folder
  # (file_path relative to it). Raises Errors::NotFound when it's not there.
  def read(file_path:)
    raise NotImplementedError, "#{self.class}#read not implemented"
  end
end
