# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

module Conveyance
  class UnbuiltMoverTest < Minitest::Test
    def test_says_moving_is_not_built_yet_and_answers_status_2
      err = StringIO.new

      status = UnbuiltMover.new(err:).call(Project.new("/work/shop"), Options.new(check: false, quiet: false, project: nil))

      assert_equal 2, status
      assert_equal "conveyance: moving doc comments is not built yet\n", err.string
    end

    def test_says_the_same_with_check
      err = StringIO.new

      status = UnbuiltMover.new(err:).call(Project.new("/work/shop"), Options.new(check: true, quiet: true, project: "gems/shop"))

      assert_equal 2, status
      assert_equal "conveyance: moving doc comments is not built yet\n", err.string
    end
  end
end
