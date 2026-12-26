# frozen_string_literal: true

require "open3"
require "rbconfig"
require "tmpdir"

# The files of lib/ that rake mutation verifies before a push: those that
# changed since trunk, and those that a test ran at trunk before it lost lines.
# A change can let a defect go unnoticed in any other file, and CI, which
# verifies every file, finds that one.
class MutationScope
  # Trunk passed the gate, so the change to check starts where HEAD left it.
  TRUNK = "origin/trunk"

  LIB = %r{\Alib/.+\.rb\z}
  TEST = %r{\Atest/.+_test\.rb\z}

  # Any of these can change what every test finds.
  SHARED = %r{\A(?:Gemfile(?:\.lock)?|[^/]+\.gemspec|mise[^/]*\.toml|\.config/pym/.+|test/(?!tasks/|.+_test\.rb\z).+)\z}

  EVERY_FILE = "To verify every file now, run: bundle exec rake mutation CI=true"

  # Prints the files of lib/ that a file of tests runs.
  TRACER = File.expand_path("executed_files.rb", __dir__)

  # Raised when the answer is every file, with the reason to print.
  Unknown = Class.new(StandardError)

  # Git sets variables for a hook that point a git command at the hook's
  # repository and index, whatever folder the command runs in.
  def self.environment = ENV.keys.grep(/\AGIT_/).to_h { [it, nil] }

  def initialize(root)
    @root = root
  end

  # The files to verify, or nil for every file. Says on standard error what it
  # leaves to CI, and why.
  def files
    base = git("merge-base", "HEAD", TRUNK).chomp
    counts = line_counts_since(base)
    changed = counts.keys | git("ls-files", "--others", "--exclude-standard", "-z").split("\0")
    selected = (changed.grep(LIB) | run_by(weakened(counts), base)).select { File.file?(File.join(@root, it)) }.sort
    warn(summary(selected), *changed.grep(SHARED).map { "#{it} changed, which can affect every test." }, EVERY_FILE)
    selected
  rescue Unknown => e
    warn(e.message)
  end

  private def summary(selected)
    return "rake mutation: skipped. Your change since #{TRUNK} selects no file of lib/, so CI verifies them all." if selected.empty?

    "rake mutation: verifying #{selected.join(', ')}. CI verifies every other file of lib/."
  end

  # How many lines each tracked file lost since +base+, by its path.
  private def line_counts_since(base)
    records = git("diff", "--numstat", "--no-renames", "-z", base).split("\0")
    records.map { it.split("\t", 3) }.to_h { |_added, deleted, path| [path, deleted] }
  end

  # An added line can weaken a test too, as skip does. Selecting on added lines
  # would trace nearly every change to a test, so CI is left to catch those.
  private def weakened(counts) = counts.filter_map { |path, deleted| path if TEST.match?(path) && deleted != "0" }

  # What a weakened test guarded is what it ran at the base, so this runs it in
  # the tree of the base. Against the code as it is now, a test whose assertion
  # changed along with the code would fail, and every file would be verified.
  private def run_by(tests, base)
    return [] if tests.empty?

    Dir.mktmpdir do |folder|
      tree = File.join(folder, "tree", "")
      check_out(base, tree, index: File.join(folder, "index"))
      tests.flat_map { trace(it, tree) }.uniq
    end
  end

  # An index of its own leaves the repository's as it is.
  private def check_out(commit, tree, index:)
    git("read-tree", commit, environment: { "GIT_INDEX_FILE" => index })
    git("checkout-index", "--all", "--prefix=#{tree}", environment: { "GIT_INDEX_FILE" => index })
  end

  private def trace(test, tree) = output_of(RbConfig.ruby, TRACER, test, folder: tree).split("\0")

  private def git(*, **) = output_of("git", *, **)

  private def output_of(*command, folder: @root, environment: {})
    variables = self.class.environment.merge(environment)
    output, errors, status = Open3.capture3(variables, *command, chdir: folder, binmode: true)
    return output if status.success?

    raise Unknown, "Verifying every file, because #{command.join(' ')} failed:\n#{errors}"
  end
end
