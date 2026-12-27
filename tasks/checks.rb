# frozen_string_literal: true

require_relative "check"

# Runs checks at once, each in a process of its own. In one process, Rake tasks
# would share a working folder: RuboCop changes it while it loads its settings,
# and RDoc then looks for the project's files in another folder.
class Checks
  def initialize(checks)
    @checks = checks
  end

  # Runs the checks, prints how each ended as it ends, and returns those that
  # failed, in the order given.
  def failures
    running = @checks.to_h { |check| [check, Thread.new { finish(check) }] }
    running.reject { |_check, thread| thread.value }.keys
  end

  private def finish(check)
    result = check.result
    # One write, since another thread can write between two.
    $stdout.write(result.to_s)
    # A pipe's reader sees each check as it ends.
    $stdout.flush
    result.passed?
  end
end
