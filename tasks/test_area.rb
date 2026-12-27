# frozen_string_literal: true

require_relative "checks"
require_relative "test_parts"

# Tests that run together, and the files of lib/ that they answer for: each line
# and each branch of those has to run in these tests, so that the gate can demand
# it of one area alone. An area that has none measures nothing.
TestArea = Data.define(:name, :tests, :code) do
  # The areas of the project's +tests+ and +code+. Those of JavaScript, of Doxygen,
  # and of the Rake tasks are apart because they start other programs, which takes
  # most of the time. The core never loads a language, and Steep checks what it gives
  # to one.
  def self.all(tests: Dir["test/**/*.rb"], code: Dir["lib/**/*.rb"])
    tasks = tests.grep(%r{\Atest/tasks/})
    languages = %w[javascript doxygen].map do |language|
      files = %r{/conveyance/#{language}(?:_test)?(?:\.rb\z|/)}
      new(name: language, tests: tests.grep(files), code: code.grep(files))
    end
    rest = new(name: "lib", tests: tests - tasks - languages.flat_map(&:tests), code: code - languages.flat_map(&:code))
    [rest, *languages, new(name: "tasks", tests: tasks, code: [])]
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
