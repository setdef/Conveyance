# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/test_area"

class TestAreaTest < Minitest::Test
  TESTS = %w[test/pages_test.rb test/conveyance/plan_test.rb test/conveyance/javascript_test.rb test/conveyance/javascript/reader_test.rb test/conveyance/doxygen_test.rb test/conveyance/doxygen/copy_test.rb test/tasks/gate_test.rb].freeze
  CODE = %w[lib/conveyance/plan.rb lib/conveyance/javascript.rb lib/conveyance/javascript/reader.rb lib/conveyance/doxygen.rb lib/conveyance/doxygen/copy.rb].freeze

  def test_every_test_and_every_file_of_lib_is_in_one_area
    lib, javascript, doxygen, tasks = TestArea.all(tests: TESTS, code: CODE).map(&:to_h)

    assert_equal({ name: "lib", tests: TESTS[0..1], code: CODE[0..0] }, lib)
    assert_equal({ name: "javascript", tests: TESTS[2..3], code: CODE[1..2] }, javascript)
    assert_equal({ name: "doxygen", tests: TESTS[4..5], code: CODE[3..4] }, doxygen)
    assert_equal({ name: "tasks", tests: TESTS[6..], code: [] }, tasks)
  end
end
