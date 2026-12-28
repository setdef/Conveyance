# frozen_string_literal: true

require_relative "../test_helper"
require "conveyance/doxygen"
require_relative "../../tasks/doxygen_check"

# This needs the Doxygen on PATH, so it is one of the tests of Doxygen.
class DoxygenCheckTest < Minitest::Test
  def test_passes_an_app_that_moves_the_comments
    app = AppCheck::Run.new([RbConfig.ruby, "-I", File.expand_path("../../lib", __dir__), File.expand_path("../../exe/conveyance", __dir__)])

    assert DoxygenCheck.new(app:).call
  end
end
