# frozen_string_literal: true

require_relative "test_helper"
require_relative "new_texts"
require "conveyance/doxygen"
require "tmpdir"

# Plans the moves of a C or C++ project from the text of its files, with the Doxygen on
# PATH. mise.toml lists its version.
module DoxygenProject
  include NewTexts

  # The copies that Doxygen reads go here.
  FOLDER = Dir.mktmpdir
  Minitest.after_run { FileUtils.remove_entry(FOLDER) }

  # One reader for every test, so that the same files are read once.
  READER = Conveyance::Doxygen::Reader.new(Conveyance::Doxygen::Press.new(Conveyance::Doxygen::Installation.on_path, Conveyance::Doxygen::Scratch.new(root: FOLDER)))

  LANGUAGE = Conveyance::Doxygen.new(reader: READER)

  def plan(files, left: NOTHING_LEFT) = Conveyance::Plan.new(LANGUAGE, Conveyance::Sources.new(files), left:)

  # Each move of a project without problems.
  def moves(files)
    found = plan(files)

    assert_empty found.problems.map(&:to_s)
    found.moves.map(&:to_s)
  end

  def problems(files) = plan(files).problems.map(&:to_s)

  # Asserts that a move changes the files into these, and that a second one has nothing
  # to do.
  def assert_moved(before, after)
    moved = plan(before)

    assert_empty moved.problems.map(&:to_s)
    assert_equal after, before.merge(new_texts(moved))
    assert_stays after
  end

  # Asserts that every comment stays where it is, and that none is a problem.
  def assert_stays(files)
    found = plan(files)

    assert_empty found.moves.map(&:to_s) + found.problems.map(&:to_s)
  end
end
