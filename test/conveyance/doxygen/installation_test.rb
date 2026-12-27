# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxygenInstallationTest < Minitest::Test
  # A place in which a program does its work at the first of `results` that is true.
  Place = Struct.new(:results, :asked) do
    def work?(program)
      asked << program
      results.shift
    end
  end

  def work_in(*results)
    place = Place.new(results, [])
    Conveyance::Doxygen::Installation.on_path.work_in(place)
    place.asked
  end

  def test_tries_again_after_a_fault
    path = Conveyance::Doxygen::Installation.on_path.path

    assert_equal [path], work_in(true)
    assert_equal [path] * 3, work_in(false, false, true)
  end

  def test_gives_up_after_three
    error = assert_raises(Conveyance::Unready) { work_in(false, false, false, true) }

    assert_match(/ ended before it had read the project's files, three times\. Try another version of Doxygen\z/, error.message)
  end

  def test_says_how_to_get_doxygen
    error = assert_raises(Conveyance::Unready) { Conveyance::Doxygen::Installation.new(search_path: "", name: "doxygen").work_in(nil) }

    assert_equal "doxygen comments are read with Doxygen, and there is no doxygen on your PATH. Install it with your package manager, or from https://www.doxygen.nl/download.html", error.message
  end

  def test_refuses_what_is_too_old_before_it_runs
    ruby = Conveyance::Doxygen::Installation.new(search_path: File.dirname(RbConfig.ruby), name: File.basename(RbConfig.ruby))
    place = Place.new([true], [])

    assert_raises(Conveyance::Unready) { ruby.work_in(place) }
    assert_empty place.asked
  end
end
