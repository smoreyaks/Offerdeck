require "rails_helper"
require "tmpdir"

RSpec.describe LocalDiskStorageAdapter do
  subject(:adapter) { described_class.new(user_id: 7, root: root) }

  let(:root) { Dir.mktmpdir }

  after { FileUtils.rm_rf(root) }

  it "honors the FileStoragePort contract" do
    expect(adapter).to be_a(FileStoragePort)
  end

  it "writes the bytes into the account's own folder and returns the relative file_path" do
    path = adapter.store(file_name: "cv.pdf", bytes: "%PDF-1.7 body")

    expect(path).to eq("cv.pdf")
    expect(File.binread(File.join(root, "user_7", "cv.pdf"))).to eq("%PDF-1.7 body")
  end

  it "keeps each account's files apart" do
    adapter.store(file_name: "cv.pdf", bytes: "%PDF mine")
    described_class.new(user_id: 8, root: root).store(file_name: "cv.pdf", bytes: "%PDF theirs")

    expect(adapter.read(file_path: "cv.pdf")).to eq("%PDF mine")
  end

  it "never writes outside the account's folder, whatever the file name" do
    adapter.store(file_name: "../../escape.pdf", bytes: "%PDF")

    expect(File).to exist(File.join(root, "user_7", "escape.pdf"))
    expect(File).not_to exist(File.join(root, "escape.pdf"))
  end

  it "takes its root from FILE_STORAGE_ROOT by default" do
    expect(described_class.new(user_id: 3).directory).to eq(File.join(ENV.fetch("FILE_STORAGE_ROOT"), "user_3"))
  end

  it "raises ValidationFailed when the folder can't be written" do
    File.chmod(0o500, root)

    expect { adapter.store(file_name: "cv.pdf", bytes: "%PDF") }
      .to raise_error(Errors::ValidationFailed, /EACCES.*FILE_STORAGE_ROOT/)
  ensure
    File.chmod(0o700, root)
  end

  describe "#read" do
    it "returns the bytes of a stored file" do
      adapter.store(file_name: "cv.pdf", bytes: "%PDF-1.7 body")

      expect(adapter.read(file_path: "cv.pdf")).to eq("%PDF-1.7 body")
    end

    it "raises NotFound naming the file when it's gone" do
      expect { adapter.read(file_path: "missing.pdf") }.to raise_error(Errors::NotFound, /missing\.pdf/)
    end

    it "never reads outside the account's folder" do
      FileUtils.mkdir_p(File.join(root, "user_8"))
      File.binwrite(File.join(root, "user_8", "theirs.pdf"), "secret")

      expect { adapter.read(file_path: "../user_8/theirs.pdf") }.to raise_error(Errors::NotFound)
    end
  end
end
