# frozen_string_literal: true

require_relative "test_helper"

class ConveyanceTest < Minitest::Test
  # A release version is the exact text Gem::Version prints for it, so
  # an empty or unnormalized VERSION fails here.
  def test_version_is_a_canonical_rubygems_version
    assert_equal Conveyance::VERSION, Gem::Version.new(Conveyance::VERSION).to_s
  end
end
