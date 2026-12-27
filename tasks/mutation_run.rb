# frozen_string_literal: true

require "fileutils"
require_relative "red_rabbit"

# A run of pym that passes only when pym could tell, for every red rabbit,
# whether the tests detect it. pym alone exits with 0 when the tests of one ran
# out of time or were killed, and that can hide a miss.
class MutationRun
  LOG = "reports/mutation/mutation.json"
  STORED_RESULTS = "reports/pym-incremental.json"

  NO_ANSWER = "\nVerification failed, because pym can't tell whether the tests detect these red rabbits:"

  WHAT_TO_DO = <<~TEXT

    Run the same command again. A busy computer can cause this, and the next run tries them again.
    If one never gets an answer, its change may make the tests run forever, or end their process. Change the code or the tests then.
  TEXT

  LAST_WORD = "pym passed on this system. The weekly run has the last word: it runs pym on Linux, where Ruby can behave differently."

  def initialize(root, platform: RUBY_PLATFORM)
    @root = root
    @platform = platform
  end

  # Runs +command+, which is pym with its arguments, and returns whether the
  # tests detect every red rabbit. Says what pym doesn't: which ones it can't
  # tell about, and that a pass on another system than the weekly run's isn't final.
  def pass?(environment, *command)
    # An earlier run's log would pass for this one's when pym writes none.
    FileUtils.rm_f(path(LOG))
    passed = system(environment, *command, chdir: @root)
    return no_log(passed) unless File.exist?(path(LOG))

    unanswered = RedRabbit.all(File.read(path(LOG), encoding: Encoding::UTF_8)).reject(&:answer?)
    return no_answer(unanswered) if unanswered.any?

    puts LAST_WORD if passed && !@platform.include?("linux")
    passed
  end

  # pym says why itself when it can't finish.
  private def no_log(passed)
    puts "Verification failed, because pym didn't write #{LOG}." if passed
    false
  end

  private def no_answer(red_rabbits)
    # pym stores a Timeout, and would reuse it in the next run. It doesn't
    # document the file's format, so all of the results go.
    FileUtils.rm_f(path(STORED_RESULTS))
    puts NO_ANSWER, red_rabbits, WHAT_TO_DO
    false
  end

  private def path(name) = File.join(@root, name)
end
