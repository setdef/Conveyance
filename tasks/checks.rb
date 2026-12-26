# frozen_string_literal: true

require "rbconfig"

# Runs Rake tasks that check the project, each in a process of its own. In one
# process they would share a working folder: RuboCop changes it while it loads
# its settings, and RDoc then looks for the project's files in another folder.
class Checks
  # +rake+ is the command that runs the task whose name follows it.
  def initialize(rake = [RbConfig.ruby, Gem.bin_path("rake", "rake")])
    @rake = rake
  end

  # Runs the checks as +failures+ does, and returns whether they all passed. The
  # last line says which failed. It goes where the checks print, because a CI job's
  # log can have what goes to standard error in the middle of a check's output.
  def pass?(first:, at_once:)
    failed = failures(first:, at_once:)
    return true if failed.empty?

    puts "\nThe gate failed: #{failed.join(', ')}. To run one check alone: bundle exec rake #{failed.first}"
    false
  end

  # Runs the first check alone, and then the others at once. Returns those that
  # failed, in the order given. Each of the others is printed whole as it ends,
  # so that no two mix.
  def failures(first:, at_once:)
    passed = { first => system(*@rake, first) }
    running = at_once.to_h { |check| [check, Thread.new { finish(check) }] }
    passed.merge(running.transform_values(&:value)).reject { |_check, success| success }.keys
  end

  private def finish(check)
    start = now
    words = IO.popen([*@rake, check, { err: %i[child out], in: File::NULL }], &:read)
    success = $?.success?
    # One write, since another thread can write between two.
    $stdout.write("\n== #{check}: #{success ? 'passed' : 'FAILED'} in #{(now - start).round(1)} s\n#{words}")
    # A pipe's reader sees each check as it ends.
    $stdout.flush
    success
  end

  private def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
end
