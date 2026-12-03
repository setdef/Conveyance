# frozen_string_literal: true

require_relative "../test_helper"

module Conveyance
  class ExitStatusesTest < Minitest::Test
    def test_lists_each_status_with_its_meaning
      statuses = [exit_code(0, "Done."), exit_code(130, "You pressed Ctrl-C.")]

      assert_equal <<~TEXT, ExitStatuses.new(statuses).to_s
        Exit status:
          0    Done.
          130  You pressed Ctrl-C.
      TEXT
    end

    def test_wraps_a_long_meaning_under_its_first_line
      meaning = "#{(%w[word] * 14).join(' ')} #{(%w[more] * 10).join(' ')}"

      assert_equal <<~TEXT, ExitStatuses.new([exit_code(2, meaning)]).to_s
        Exit status:
          2  word word word word word word word word word word word word word word more
             more more more more more more more more more
      TEXT
    end

    def test_lists_nothing_for_a_program_with_no_statuses
      assert_equal "", ExitStatuses.new([]).to_s
    end

    private

    def exit_code(code, meaning) = Ferro::UsageLib::SpecExitCode.new(code, meaning)
  end
end
