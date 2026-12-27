# frozen_string_literal: true

require_relative "test_helper"

class ReadmeTest < Minitest::Test
  # The picture of how a run or a check ended. GitHub says "failing" for a run
  # that a newer push replaced, and for one that it had no computer for, and
  # these pictures repeat it. So none of them is true whenever a person looks.
  CHECK_RESULT = %r{\S*(?:/badge\.svg|img\.shields\.io/github/(?:actions/|check|status/))\S*}

  def test_no_badge_says_how_a_check_ended
    readme = File.read(File.expand_path("../README.md", __dir__), encoding: Encoding::UTF_8)

    assert_empty readme.scan(CHECK_RESULT)
  end
end
