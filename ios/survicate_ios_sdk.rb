require "digest"
require "fileutils"
require "tmpdir"

module SurvicateIosSdk
  RELEASE_URL = "https://repo.survicate.com/ios/%s/Survicate.zip".freeze
  SDK_DIRECTORY = "survicate-ios-sdk".freeze
  FRAMEWORK_NAME = "Survicate.xcframework".freeze

  module_function

  def version(package_root)
    manifest = File.join(package_root, "Package.swift")
    File.read(manifest)[/^let survicateVersion: Version = "([^"]+)"/, 1] ||
      raise("[Survicate] Could not read survicateVersion from #{manifest}.")
  end

  def install_xcframework(version:, sha256:, package_root:)
    sdk_root = File.join(package_root, SDK_DIRECTORY)
    destination = File.join(sdk_root, version)

    FileUtils.mkdir_p(sdk_root)
    File.open(sdk_root) do |lock|
      lock.flock(File::LOCK_EX)
      unless installed?(destination)
        extract(cached_zip(version, sha256), destination)
        remove_other_versions(sdk_root, version)
      end
    end

    File.join(SDK_DIRECTORY, version, FRAMEWORK_NAME)
  end

  def installed?(destination)
    File.exist?(File.join(destination, FRAMEWORK_NAME, "Info.plist"))
  end

  def cache_dir
    ENV["SURVICATE_IOS_SDK_CACHE_DIR"] || File.join(Dir.home, "Library", "Caches", "survicate-react-native")
  end

  def cached_zip(version, sha256)
    zip_path = File.join(cache_dir, version, "Survicate.zip")
    return zip_path if File.exist?(zip_path) && checksum(zip_path) == sha256

    download(format(RELEASE_URL, version), zip_path, sha256)
    zip_path
  end

  def download(url, zip_path, sha256)
    FileUtils.mkdir_p(File.dirname(zip_path))
    download_path = "#{zip_path}.#{Process.pid}.download"
    $stderr.puts "[Survicate] Downloading the Survicate iOS SDK from #{url}"

    unless system("curl", "--fail", "--silent", "--show-error", "--location", "--retry", "3", "--connect-timeout", "30", "--output", download_path, url)
      raise "[Survicate] Could not download #{url}. Check your network connection, or place the file at #{zip_path}. " \
            "Set SURVICATE_IOS_SDK_CACHE_DIR to use a different cache directory."
    end

    actual = checksum(download_path)
    unless actual == sha256
      raise "[Survicate] Checksum mismatch for #{url}: expected #{sha256}, got #{actual}."
    end

    File.rename(download_path, zip_path)
  ensure
    FileUtils.rm_f(download_path) if download_path
  end

  def extract(zip_path, destination)
    FileUtils.mkdir_p(destination)
    Dir.mktmpdir("extract-", destination) do |temporary_directory|
      unless system("unzip", "-q", zip_path, "-d", temporary_directory)
        raise "[Survicate] Could not unzip #{zip_path}."
      end

      framework_path = File.join(destination, FRAMEWORK_NAME)
      FileUtils.rm_rf(framework_path)
      File.rename(File.join(temporary_directory, FRAMEWORK_NAME), framework_path)
    end
  end

  def remove_other_versions(sdk_root, version)
    (Dir.children(sdk_root) - [version]).each { |entry| FileUtils.rm_rf(File.join(sdk_root, entry)) }
  end

  def checksum(path)
    Digest::SHA256.file(path).hexdigest
  end
end
