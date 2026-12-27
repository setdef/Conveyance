# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../new_texts"
require_relative "../made_up_language"
require "tmpdir"

# A plan for a project that leaves files alone. Its folders are on disk, since
# that is where a path is known to be in one.
class OpenReadingTest < Minitest::Test
  include NewTexts

  def setup
    @root = File.realpath(Dir.mktmpdir)
    %w[lib/kept sig/kept].each { |folder| FileUtils.mkdir_p(File.join(@root, folder)) }
  end

  def teardown = FileUtils.remove_entry(@root)

  def plan(files, selection: Conveyance::WholeProject.new)
    files.each { |file, text| File.write(File.join(@root, file), text) }
    left = Conveyance::LeftAlone.new(%w[lib/kept sig/kept], root: @root)
    Conveyance::Plan.new(MadeUpLanguage.new, Conveyance::Sources.new(files), selection:, left:)
  end

  def outcome(files, selection = Conveyance::WholeProject.new) = plan(files, selection:).then { |made| [made.moves.map(&:to_s), made.problems.map(&:to_s), new_texts(made)] }

  NOTHING = [[], [], {}].freeze

  def test_a_comment_in_a_file_left_alone_stays
    assert_equal NOTHING, outcome("lib/kept/a.txt" => "pay: Takes it.\nrefund: Gives it back.\n!Broken.\n", "sig/a.txt" => "pay\n")
  end

  def test_no_comment_goes_onto_a_declaration_in_a_file_left_alone
    assert_equal NOTHING, outcome("lib/a.txt" => "pay: Takes it.\n", "sig/kept/a.txt" => "pay: Old text.\n")
  end

  def test_a_comment_goes_to_a_declaration_that_is_not_left_alone
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/b.txt" => "pay\n", "sig/kept/a.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay -> sig/b.txt:1"], plan(files).moves.map(&:to_s)
  end

  # MadeUpLanguage has the home of lib/a.txt at sig/a.txt.
  def test_a_comment_that_nothing_declares_stays_when_its_home_is_left_alone
    File.write(File.join(@root, "sig/kept/a.txt"), "")
    File.symlink("kept/a.txt", File.join(@root, "sig/a.txt"))

    assert_equal NOTHING, outcome("lib/a.txt" => "pay: Takes it.\n")
  end

  def test_a_problem_with_a_comment_that_stays_does_not_count
    assert_equal NOTHING, outcome("lib/a.txt" => "pay: Pinned. Keep.\n", "sig/kept/a.txt" => "pay\n")
  end

  def test_a_comment_on_two_names_stays_when_either_has_to
    assert_equal NOTHING, outcome("lib/a.txt" => "pay,refund: Settles.\n", "sig/a.txt" => "pay\n", "sig/kept/a.txt" => "refund\n")
  end

  def test_a_run_about_a_file_that_is_left_alone_changes_nothing
    selection = Conveyance::Selection.new(%w[lib/kept sig/kept], root: @root, from: @root)

    assert_equal NOTHING, outcome({ "lib/kept/a.txt" => "pay: Takes it.\n!Broken.\n", "sig/kept/a.txt" => "pay\n" }, selection)
  end

  def test_offers_no_home_that_is_left_alone
    File.write(File.join(@root, "sig/kept/a.txt"), "")

    assert_equal ["lib/a.txt:1: pay is declared at sig/b.txt:1 and sig/c.txt:1. Keep one of them, or move it to sig/a.txt."], outcome("lib/a.txt" => "pay: Takes it.\n", "sig/b.txt" => "pay\n", "sig/c.txt" => "pay\n")[1]
  end

  def test_says_to_move_nowhere_when_every_home_is_left_alone
    File.write(File.join(@root, "sig/kept/a.txt"), "")
    File.symlink("kept/a.txt", File.join(@root, "sig/a.txt"))

    assert_equal ["lib/a.txt:1: pay is declared at sig/b.txt:1 and sig/c.txt:1. Keep one of them."], outcome("lib/a.txt" => "pay: Takes it.\n", "sig/b.txt" => "pay\n", "sig/c.txt" => "pay\n")[1]
  end

  def test_a_comment_whose_home_is_not_left_alone_needs_a_declaration
    assert_equal ["lib/a.txt:1: pay has no declaration. Declare it in sig/a.txt."], outcome("lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "")[1]
  end
end
