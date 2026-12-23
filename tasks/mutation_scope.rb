# frozen_string_literal: true

require "fileutils"
require "open3"
require "rbconfig"
require "tmpdir"

# The files of lib/ that rake mutation verifies before a push: those where the
# change since trunk can make the tests miss a defect. CI verifies them all.
class MutationScope
  # Trunk passed the gate, so the change to check starts where HEAD left it.
  TRUNK = "origin/trunk"

  LIB = %r{\Alib/.+\.rb\z}
  TEST = %r{\Atest/.+_test\.rb\z}

  # No test reads these. Any other file, such as the test helper or
  # Gemfile.lock, can change what any test does.
  INERT = %r{\A(?:docs|sig|steep|\.github)/|\.md\z}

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

  # The files to verify, or nil for every file.
  def files
    base = git("merge-base", "HEAD", TRUNK).chomp
    counts = line_counts_since(base)
    changed = counts.keys | git("ls-files", "--others", "--exclude-standard", "-z").split("\0")
    reaching = changed.find { !(LIB.match?(it) || TEST.match?(it) || INERT.match?(it)) }
    raise(Unknown, "Verifying every file, because #{reaching} changed.") if reaching

    (changed.grep(LIB) | run_by(weakened(counts), base)).select { File.file?(File.join(@root, it)) }.sort
  rescue Unknown => e
    warn(e.message)
  end

  # How many lines each tracked file lost since +base+, by its path.
  private def line_counts_since(base)
    records = git("diff", "--numstat", "--no-renames", "-z", base).split("\0")
    records.map { it.split("\t", 3) }.to_h { |_added, deleted, path| [path, deleted] }
  end

  # A test can stop rejecting a defect only when it loses a line: an added test
  # or assertion rejects no less than before.
  private def weakened(counts) = counts.filter_map { |path, deleted| path if TEST.match?(path) && deleted != "0" }

  # What a weakened test guarded is what it ran as it was at the base, so this
  # runs that version of it, against the code as it is now.
  private def run_by(tests, base)
    return [] if tests.empty?

    Dir.mktmpdir do |folder|
      check_out_tests(base, folder)
      tests.flat_map { trace(File.join(folder, it)) }.uniq
    end
  end

  private def check_out_tests(base, folder)
    git("ls-tree", "-r", "--name-only", "-z", base, "--", "test").split("\0").each do |path|
      copy = File.join(folder, path)
      FileUtils.mkdir_p(File.dirname(copy))
      File.binwrite(copy, git("show", "#{base}:#{path}"))
    end
  end

  private def trace(test) = output_of(RbConfig.ruby, TRACER, test).split("\0")

  private def git(*) = output_of("git", *)

  private def output_of(*command)
    output, errors, status = Open3.capture3(self.class.environment, *command, chdir: @root, binmode: true)
    return output if status.success?

    raise Unknown, "Verifying every file, because #{command.join(' ')} failed:\n#{errors}"
  end
end
