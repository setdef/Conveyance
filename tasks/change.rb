# frozen_string_literal: true

require "open3"

# What the project at +root+ has that trunk doesn't, committed or not.
class Change
  TRUNK = "origin/trunk"

  # Raised when git can't tell, with the reason to print.
  Unknown = Class.new(StandardError)

  # Git sets variables for a hook that point a git command at the hook's
  # repository and index, whatever folder the command runs in.
  def self.environment = ENV.keys.grep(/\AGIT_/).to_h { [it, nil] }

  def initialize(root)
    @root = root
  end

  # The paths of the files that differ, those deleted and those not tracked too.
  def files = lines_lost.keys | git("ls-files", "--others", "--exclude-standard", "-z").split("\0")

  # How many lines each tracked file lost since trunk, by its path. A rename
  # counts as both of its files. git has a dash for a binary file.
  def lines_lost = @lines_lost ||= read_lines_lost

  private def read_lines_lost
    base = git("merge-base", "HEAD", TRUNK).chomp
    records = git("diff", "--numstat", "--no-renames", "-z", base).split("\0")
    records.map { it.split("\t", 3) }.to_h { |_added, deleted, path| [path, deleted] }
  end

  private def git(*arguments)
    output, errors, status = Open3.capture3(self.class.environment, "git", *arguments, chdir: @root, binmode: true)
    return output.force_encoding(Encoding::UTF_8) if status.success?

    raise Unknown, "git #{arguments.join(' ')} failed:\n#{errors}"
  end
end
