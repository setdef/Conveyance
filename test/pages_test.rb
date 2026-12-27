# frozen_string_literal: true

require_relative "test_helper"

# What holds for every Markdown page of the repository.
class PagesTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  # The picture of how a run or a check ended. GitHub says "failing" for a run
  # that a newer push replaced, and for one that it had no computer for, and
  # these pictures repeat it. So none of them is true whenever a person looks.
  CHECK_RESULT = %r{\S*(?:/badge\.svg|img\.shields\.io/github/(?:actions/|check|status/))\S*}

  def test_no_badge_says_how_a_check_ended
    pages = Dir.glob("{*.md,docs/**/*.md}", base: ROOT)

    refute_empty pages
    pages.each { |page| assert_empty File.read(File.join(ROOT, page), encoding: Encoding::UTF_8).scan(CHECK_RESULT), page }
  end
end
