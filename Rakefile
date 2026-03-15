require 'json'
require 'net/http'
require 'uri'
require 'fileutils'
require 'tempfile'
require 'zip' rescue nil

ECLIPSE_DOWNLOADS_BASE = "https://download.eclipse.org/eclipse/downloads"
VENDOR_DIR = File.expand_path("vendor/swt", __dir__)
VERSION_FILE = File.expand_path("lib/swt/version.rb", __dir__)

# Maps our jar names to the SWT zip name patterns
# Pattern: swt-{version}-{zip_platform_suffix}.zip
PLATFORM_MAP = {
  "swt-osx64.jar"          => "cocoa-macosx-x86_64",
  "swt-osx-aarch64.jar"    => "cocoa-macosx-aarch64",
  "swt-linux64.jar"        => "gtk-linux-x86_64",
  "swt-linux-aarch64.jar"  => "gtk-linux-aarch64",
  "swt-win64.jar"          => "win32-win32-x86_64",
  "swt-win-aarch64.jar"    => "win32-win32-aarch64",
}

def fetch_json(url)
  uri = URI(url)
  response = Net::HTTP.get_response(uri)
  raise "Failed to fetch #{url}: #{response.code}" unless response.is_a?(Net::HTTPSuccess)
  JSON.parse(response.body)
end

def download_file(url, dest)
  uri = URI(url)
  Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
    request = Net::HTTP::Get.new(uri)
    http.request(request) do |response|
      raise "Failed to download #{url}: #{response.code}" unless response.is_a?(Net::HTTPSuccess)
      File.open(dest, "wb") do |f|
        response.read_body { |chunk| f.write(chunk) }
      end
    end
  end
end

def extract_swt_jar(zip_path, dest_jar)
  # The zip contains swt.jar at the top level
  Zip::File.open(zip_path) do |zip|
    entry = zip.find_entry("swt.jar")
    raise "swt.jar not found in #{zip_path}" unless entry
    File.open(dest_jar, "wb") do |f|
      f.write(entry.get_input_stream.read)
    end
  end
end

namespace :swt do
  desc "Check the latest available SWT version"
  task :check do
    data = fetch_json("#{ECLIPSE_DOWNLOADS_BASE}/data.json")
    latest = data["releases"]&.first
    abort "No releases found in data.json" unless latest

    version = latest["label"]
    puts "Latest SWT version: #{version}"
    puts "Release date: #{latest["date"]}"
    puts "Drop path: #{latest["path"]}"

    require_relative "lib/swt/version"
    puts "Current gem version: #{Swt::VERSION}"

    if Swt::VERSION == "#{version}.0"
      puts "Already up to date!"
    else
      puts "Run `rake swt:update` to update."
    end
  end

  desc "Update SWT jars to the latest version"
  task :update do
    begin
      require 'zip'
    rescue LoadError
      abort "The 'rubyzip' gem is required. Install it with: gem install rubyzip"
    end

    data = fetch_json("#{ECLIPSE_DOWNLOADS_BASE}/data.json")
    latest = data["releases"]&.first
    abort "No releases found in data.json" unless latest

    drop_path = latest["path"]
    version = latest["label"]
    puts "Updating to SWT #{version} (#{drop_path})..."

    drop_url = "#{ECLIPSE_DOWNLOADS_BASE}/#{drop_path}"

    PLATFORM_MAP.each do |jar_name, platform_suffix|
      zip_name = "swt-#{version}-#{platform_suffix}.zip"
      zip_url = "#{drop_url}/#{zip_name}"
      dest_jar = File.join(VENDOR_DIR, jar_name)

      print "  Downloading #{zip_name}... "
      Dir.mktmpdir do |tmpdir|
        zip_path = File.join(tmpdir, zip_name)
        download_file(zip_url, zip_path)
        puts "extracting... "
        extract_swt_jar(zip_path, dest_jar)
      end
      puts "  -> #{jar_name}"
    end

    # Update version.rb
    new_version = "#{version}.0"
    File.write(VERSION_FILE, <<~RUBY)
      module Swt
        VERSION = "#{new_version}"
      end
    RUBY
    puts "Updated version to #{new_version}"

    puts "\nDone! Don't forget to update CHANGELOG.md."
  end
end
