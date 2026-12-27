# frozen_string_literal: true

require_relative "test_helper"

# What holds for every Markdown page of the repository.
class PagesTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  # The settings of an example, whatever it is indented by.
  SETTINGS = /^ *```kdl\n(.*?)^ *```$/m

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
