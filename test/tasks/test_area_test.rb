# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/test_area"

class TestAreaTest < Minitest::Test
  TESTS = %w[test/pages_test.rb test/conveyance/plan_test.rb test/conveyance/javascript_test.rb test/conveyance/javascript/reader_test.rb test/conveyance/doxygen_test.rb test/conveyance/doxygen/copy_test.rb test/tasks/doxygen_check_test.rb test/tasks/gate_test.rb].freeze
  CODE = %w[lib/conveyance/plan.rb lib/conveyance/javascript.rb lib/conveyance/javascript/reader.rb lib/conveyance/doxygen.rb lib/conveyance/doxygen/copy.rb].freeze

  def test_every_test_and_every_file_of_lib_is_in_one_area
    lib, javascript, doxygen, tasks = TestArea.all(tests: TESTS, code: CODE).map(&:to_h)

    assert_equal({ name: "lib", tests: TESTS[0..1], code: CODE[0..0] }, lib)
    assert_equal({ name: "javascript", tests: TESTS[2..3], code: CODE[1..2] }, javascript)
    assert_equal({ name: "doxygen", tests: TESTS[4..6], code: CODE[3..4] }, doxygen)
    assert_equal({ name: "tasks", tests: TESTS[7..], code: [] }, tasks)
  end

  def test_leaves_out_an_area_only_by_its_name_and_says_so
    areas = TestArea.all(tests: TESTS, code: CODE)

    assert_equal [areas, []], TestArea.without([], areas)
    chosen, said = TestArea.without(["doxygen"], areas)

    assert_equal %w[lib javascript tasks], chosen.map(&:name)
    assert_equal ["Left out the tests of doxygen, since LEAVE_OUT has it"], said
  end

  def test_refuses_the_name_of_no_area
    _out, err = capture_io { assert_raises(SystemExit) { TestArea.without(%w[doxygn lib], TestArea.all(tests: TESTS, code: CODE)) } }

    assert_equal "LEAVE_OUT has doxygn, and the areas of the tests are lib, javascript, doxygen, tasks\n", err
  end
end
