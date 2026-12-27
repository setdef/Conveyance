# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxygenReleaseTest < Minitest::Test
  def release(version) = Conveyance::Doxygen::Release.new(version:)

  def test_takes_the_oldest_and_what_came_later
    assert_equal([nil] * 4, %w[1.9.1 1.9.8 1.18.0 10.0.0].map { |version| release(version).confirm("doxygen") })
  end

  def test_refuses_an_older_one
    error = assert_raises(Conveyance::Unready) { release("1.9.0").confirm("/usr/bin/doxygen") }

    assert_equal "/usr/bin/doxygen is Doxygen 1.9.0, and Conveyance reads doxygen comments with Doxygen 1.9.1 or later. Install a newer one", error.message
  end

  def test_asks_the_program
    assert_match(/\A1\.\d+\.\d+\z/, Conveyance::Doxygen::Release.of(Conveyance::Doxygen::Installation.on_path.path).version)
    # A program that says something else is no Doxygen.
    assert_equal "0", Conveyance::Doxygen::Release.of(RbConfig.ruby).version
  end
end
