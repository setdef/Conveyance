# frozen_string_literal: true

require "json"

# The software bill of materials that Outfit's build of Ruby comes with, which
# goes with its notices. An app has both in its notices/outfit folder.
class RuntimeNotices
  FILE = "sbom.spdx.json"

  # +folder+ is the one that has the notices.
  def initialize(folder)
    @folder = folder
  end

  # Whether the Ruby comes with that version of the gem, and so with its notices.
  def gem?(name, version) = gems.include?([name, version])

  private def gems
    @gems ||= JSON.parse(File.read(File.join(@folder, FILE), encoding: Encoding::UTF_8)).fetch("packages").filter_map do |package|
      name = package.fetch("name")[/\A(\S+) \((?:bundled|default) gem\)\z/, 1]
      [name, package.fetch("versionInfo")] if name
    end
  end
end
