# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class VersionReportTest < Minitest::Test
  def test_prints_the_version_and_the_ruby_it_runs_on
    out = StringIO.new
    console = Conveyance::Console.new(out:, err: StringIO.new)

    assert_equal 0, Conveyance::VersionReport.new.answer(console)
    assert_equal "conveyance #{Conveyance::VERSION}\n#{RUBY_DESCRIPTION}\n", out.string
  end
end
