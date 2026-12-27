# frozen_string_literal: true

require "open3"

# The files of lib/ that rake mutation verifies outside CI: those that changed
# since trunk, and the one that each test file which lost lines is named for.
# Their number depends on the change alone, so it takes no longer as the project
# grows. A change can let a defect go unnoticed in any other file, and the
# weekly run, which verifies every file, finds that one.
class MutationScope
  # Trunk passed the gate, so the change to check starts where HEAD left it.
  TRUNK = "origin/trunk"

  LIB = %r{\Alib/.+\.rb\z}

  # The files of tests that pym runs. It leaves out those of the Rake tasks.
  TEST = %r{\Atest/(?!tasks/)(.+)_test\.rb\z}

  # Any of these can change what every test finds.
  SHARED = %r{\A(?:Gemfile(?:\.lock)?|[^/]+\.gemspec|mise[^/]*\.toml|\.config/pym/.+|test/(?!tasks/|.+_test\.rb\z).+)\z}

  EVERY_FILE = "To verify every file now, run: bundle exec rake mutation CI=true"

  # Raised when there is no change to go by, with the reason to print.
  Unknown = Class.new(StandardError)

  # Git sets variables for a hook that point a git command at the hook's
  # repository and index, whatever folder the command runs in.
  def self.environment = ENV.keys.grep(/\AGIT_/).to_h { [it, nil] }

  def initialize(root, err:)
    @root = root
    @err = err
  end

  # The files to verify, or nil for every file. Says on +err+ what it leaves to
  # the weekly run, and why.
  def files
    lost = lines_lost
    changed = lost.keys | git("ls-files", "--others", "--exclude-standard", "-z").split("\0")
    weakened = lost.filter_map { |path, count| path if TEST.match?(path) && count != "0" }
    selected = (changed.grep(LIB) | weakened.map { namesake(it) }).select { exist?(it) }.sort
    @err.puts(summary(selected), *changed.grep(SHARED).map { "#{it} changed, which can affect every test." }, *weakened.map { gap(it) }, EVERY_FILE)
    selected
  rescue Unknown => e
    @err.puts(e.message)
    nil
  end

  private def summary(selected)
    return "rake mutation: skipped. Your change since #{TRUNK} selects no file of lib/, so the weekly run verifies them all." if selected.empty?

    "rake mutation: verifying #{selected.join(', ')}. The weekly run verifies every other file of lib/."
  end

  private def gap(test)
    file = namesake(test)
    return "#{test} lost lines. Of the files it runs, only #{file} is selected for that." if exist?(file)

    "#{test} lost lines, and selects no file, because there is no #{file}."
  end

  private def namesake(test) = "lib/#{test[TEST, 1]}.rb"

  private def exist?(path) = File.file?(File.join(@root, path))

  # How many lines each tracked file lost since trunk, by its path. An added
  # line can weaken a test too, as skip does, but nearly every change to a test
  # adds lines, so the weekly run is left to catch those.
  private def lines_lost
    base = git("merge-base", "HEAD", TRUNK).chomp
    records = git("diff", "--numstat", "--no-renames", "-z", base).split("\0")
    records.map { it.split("\t", 3) }.to_h { |_added, deleted, path| [path, deleted] }
  end

  private def git(*arguments)
    output, errors, status = Open3.capture3(self.class.environment, "git", *arguments, chdir: @root, binmode: true)
    return output if status.success?

    raise Unknown, "Verifying every file, because git #{arguments.join(' ')} failed:\n#{errors}"
  end
end
