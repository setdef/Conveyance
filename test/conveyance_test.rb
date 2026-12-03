# frozen_string_literal: true

require_relative "test_helper"

# Smoke test for the gem skeleton.
class ConveyanceTest < Minitest::Test
  def test_version_is_defined
    refute_nil Conveyance::VERSION
  end
end
