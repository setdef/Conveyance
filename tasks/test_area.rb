# frozen_string_literal: true

require_relative "checks"
require_relative "test_parts"

# Tests that run together, and the files of lib/ that they answer for: each line
# and each branch of those has to run in these tests, so that the gate can demand
# it of one area alone. An area that has none measures nothing.
TestArea = Data.define(:name, :tests, :code) do
  # The areas of the project's +tests+ and +code+. Those of JavaScript and of the
  # Rake tasks are apart because they start other programs, which takes most of
  # the time. The core never loads a language, and Steep checks what it gives to one.
  def self.all(tests: Dir["test/**/*.rb"], code: Dir["lib/**/*.rb"])
    javascript = %r{/conveyance/javascript(?:_test)?(?:\.rb\z|/)}
    tasks = tests.grep(%r{\Atest/tasks/})
    [
      new(name: "lib", tests: tests.grep_v(javascript) - tasks, code: code.grep_v(javascript)),
      new(name: "javascript", tests: tests.grep(javascript), code: code.grep(javascript)),
      new(name: "tasks", tests: tasks, code: []),
    ]
  end

  # Runs the tests, and ends the process when one fails or leaves out a line.
  def run
    require_relative "test_coverage"
    coverage = TestCoverage.new(name, code)
    coverage.clear
    parts = TestParts.new(tests, area: name).checks
    failures = Checks.new(parts).failures
    abort "\nTests failed in #{failures.size} of #{parts.size} parts" if failures.any?
    puts "\nEvery test passed"
    coverage.check(parts.size) if code.any?
  end
end
