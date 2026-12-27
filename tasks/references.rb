# frozen_string_literal: true

require_relative "references/command"
require_relative "references/settings"

# The pages of docs/reference/ that Conveyance's two specifications say all of.
# Each is written whole from its specification and a template, so nobody edits
# one, and a page that differs from what would be written is out of date.
class References
  # +root+ is the folder that has the specifications and docs/.
  def initialize(root)
    @root = root
  end

  # The text of each page by its path.
  def pages
    {
      "docs/reference/command.md" => CommandPage.new(File.join(@root, "conveyance.usage.kdl")).to_s,
      "docs/reference/settings.md" => SettingsPage.new(File.join(@root, "conveyance.schema.kdl")).to_s,
    }
  end

  # The paths of the pages that aren't there or say something else.
  def stale
    pages.reject { |path, text| File.file?(full(path)) && File.binread(full(path)) == text.b }.keys
  end

  def write = pages.each { |path, text| File.binwrite(full(path), text) }

  private def full(path) = File.join(@root, path)
end
