# frozen_string_literal: true

# A program that checks the project. +proof+ matches what the program prints
# only once it has done its work, since an exit status can't show that: Windows
# gives a process that Ruby's Process.kill("KILL") ends the status of success.
Check = Data.define(:name, :command, :proof) do
  # Runs the program, and returns how it ended and what it wrote.
  def result
    start = now
    words = IO.popen([*command, { err: %i[child out], in: File::NULL }], &:read).force_encoding(Encoding::UTF_8).scrub
    CheckResult.new(name:, words:, fault: fault($?, words), seconds: (now - start).round(1))
  end

  private def fault(status, words)
    return "with #{ending(status)}" unless status.success?

    "since it ended without printing #{proof.inspect}" unless proof.match?(words)
  end

  private def ending(status) = status.signaled? ? "signal #{Signal.signame(status.termsig)}" : "exit status #{status.exitstatus}"

  private def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
end

# How a check ended. +fault+ says what is wrong, and is nil for one that passed.
CheckResult = Data.define(:name, :words, :fault, :seconds) do
  def passed? = fault.nil?

  # Only a failure has the check's words, so that no other check's hide them.
  def to_s = passed? ? "\n== #{name}: passed in #{seconds} s\n" : "\n== #{name}: FAILED in #{seconds} s, #{fault}\n#{words}"
end
