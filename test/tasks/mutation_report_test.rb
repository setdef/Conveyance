# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/mutation_report"
require "json"
require "open3"
require "tmpdir"

class MutationReportTest < Minitest::Test
  def test_says_nothing_when_every_red_rabbit_is_detected
    assert_empty report(rabbit("Killed"), rabbit("Ignored"), rabbit("RuntimeError", "NameError: uninitialized constant Price::Tax", done: 0))
  end

  def test_lists_the_red_rabbits_that_are_falsely_accepted_apart_from_those_with_no_controls
    assert_equal <<~TEXT, report(rabbit("Survived"), rabbit("Killed", line: 2), rabbit("NoCoverage", line: 3))
      ## Falsely accepted

      ```
      lib/price.rb:1:6 EqualityOperator: a > b
      ```

      ## No controls

      ```
      lib/price.rb:3:6 EqualityOperator: a > b
      ```
    TEXT
  end

  def test_lists_each_red_rabbit_without_an_answer_with_the_reason
    assert_equal <<~TEXT, report(rabbit("Survived"), rabbit("Timeout", "Ran past its time limit.", line: 2))
      ## Falsely accepted

      ```
      lib/price.rb:1:6 EqualityOperator: a > b
      ```

      ## Without an answer

      ```
      [Timeout] lib/price.rb:2:6 EqualityOperator: a > b
        Ran past its time limit.
      ```
    TEXT
  end

  def test_no_line_of_a_red_rabbit_ends_the_code_block
    words = report(rabbit("Survived", replacement: "\"```\""))

    assert_includes words, "````\nlib/price.rb:1:6 EqualityOperator: \"```\"\n````\n"
  end

  def test_counts_those_that_do_not_fit
    words = report(rabbit("Survived"), rabbit("Survived", line: 2), rabbit("Survived", line: 3), limit: 50)

    assert_includes words, "lib/price.rb:1:6"
    refute_includes words, "lib/price.rb:2:6"
    assert_includes words, "2 more are in the run's log."
  end

  def test_runs_as_a_program_on_a_log
    Dir.mktmpdir do |folder|
      path = File.join(folder, "mutation.json")
      File.write(path, log(rabbit("Survived")))

      words, err, status = Open3.capture3(RbConfig.ruby, "--disable-gems", File.expand_path("../../tasks/mutation_report.rb", __dir__), path)

      assert_equal ["", 0], [err, status.exitstatus]
      assert_includes words, "lib/price.rb:1:6"
    end
  end

  private def report(*rabbits, **) = MutationReport.new(log(*rabbits), **).to_s

  private def log(*rabbits) = JSON.generate("files" => { "lib/price.rb" => { "mutants" => rabbits } })

  private def rabbit(status, reason = nil, line: 1, done: 3, replacement: "a > b")
    place = { "start" => { "line" => line, "column" => 6 } }
    { "status" => status, "statusReason" => reason, "mutatorName" => "EqualityOperator", "replacement" => replacement, "location" => place, "testsCompleted" => done }
  end
end
