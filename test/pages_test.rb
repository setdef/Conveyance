# frozen_string_literal: true

require_relative "test_helper"

# What holds for every Markdown page of the repository.
class PagesTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  # The picture of how a run or a check ended. GitHub says "failing" for a run
  # that a newer push replaced, and for one that it had no computer for, and
  # these pictures repeat it. So none of them is true whenever a person looks.
  CHECK_RESULT = %r{\S*(?:/badge\.svg|img\.shields\.io/github/(?:actions/|check|status/))\S*}

  # The settings of an example, whatever it is indented by.
  SETTINGS = /^ *```kdl\n(.*?)^ *```$/m

  def test_no_badge_says_how_a_check_ended
    pages.each { |page, text| assert_empty text.scan(CHECK_RESULT), page }
  end

  def test_conveyance_takes_the_settings_of_every_example
    examples = pages.flat_map { |page, text| text.scan(SETTINGS).map { |(settings)| [page, settings] } }

    refute_empty examples
    examples.each { |page, settings| assert_equal [settings.include?("// Wrong:"), page], [mistaken?(settings), page] }
  end

  # The text of each page by its path.
  private def pages
    @pages ||= Dir.glob("{*.md,docs/**/*.md}", base: ROOT).to_h { [it, File.read(File.join(ROOT, it), encoding: Encoding::UTF_8)] }
  end

  private def mistaken?(settings)
    Conveyance::Settings.parse(settings)
    false
  rescue Conveyance::FileError
    true
  end
end
