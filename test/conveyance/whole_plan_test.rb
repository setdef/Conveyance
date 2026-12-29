# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../made_up_language"
require_relative "../new_texts"

class WholePlanTest < Minitest::Test
  include NewTexts

  # The plan of one language for the files of its project.
  def plan(files) = Conveyance::Plan.new(MadeUpLanguage.new, Conveyance::Sources.new(files), left: NOTHING_LEFT)

  # A plan for each of `projects`, which have the files of one language each.
  def whole(*projects, unread: []) = Conveyance::WholePlan.new(plans: projects.map { |files| plan(files) }, unread:, left_out: [])

  TILL = { "lib/till.txt" => "pay: Takes it.\n", "sig/till.txt" => "pay\n" }.freeze

  WEB = { "lib/app.txt" => "pay: Opens the till.\r\n", "sig/app.txt" => "pay\r\n" }.freeze

  LOST = { "lib/app.txt" => "void: Cancels.\nopen: Opens.\n", "sig/app.txt" => "open\n" }.freeze

  UNREAD = Conveyance::FileProblem.new(spot: Conveyance::Path.new(file: "lib/b.txt"), message: "not valid UTF-8.")

  # What the settings of a documentation tool leave out.
  LeftOut = Data.define(:settings, :files) do
    def omission(selection) = Conveyance::Omission.new(settings:, files: files.select { |file| selection.include?(file) })
  end

  Only = Data.define(:files) do
    def include?(file) = files.include?(file)
  end

  def test_says_how_many_files_are_left_out_and_where
    left_out = [LeftOut.new(settings: "docs/settings", files: %w[lib/a.txt lib/b.txt]), LeftOut.new(settings: "other", files: [])]
    said = -> (selection) { Conveyance::WholePlan.new(plans: [], unread: [], left_out:).omissions(selection).map { |omission| omission.line_from("shop") } }

    assert_equal ["2 files with doc comments stay as they are, since they're left out in shop/docs/settings"], said.call(Conveyance::WholeProject.new)
    assert_equal ["1 file with a doc comment stays as it is, since it's left out in shop/docs/settings"], said.call(Only.new(files: %w[lib/b.txt sig/b.txt]))
    assert_empty said.call(Only.new(files: %w[lib/c.txt]))
  end

  def test_a_name_in_two_languages_is_two_names
    both = whole(TILL, WEB)

    assert_empty both.problems
    assert_equal ["lib/till.txt:1: pay -> sig/till.txt:1", "lib/app.txt:1: pay -> sig/app.txt:1"], both.moves.map(&:to_s)
  end

  def test_has_the_changes_of_every_language
    both = whole(TILL, WEB)

    assert_equal({ "sig/till.txt" => "pay: Takes it.\n", "lib/till.txt" => "", "sig/app.txt" => "pay: Opens the till.\r\n", "lib/app.txt" => "" }, new_texts(both))
  end

  def test_changes_the_signature_files_of_each_language_before_its_implementation
    assert_equal %w[sig/till.txt lib/till.txt sig/app.txt lib/app.txt], whole(TILL, WEB).changes.map(&:file)
  end

  def test_a_problem_in_one_language_leaves_the_files_of_every_other
    assert_empty whole(TILL, LOST).changes
    assert_empty whole(TILL, unread: [UNREAD]).changes
  end

  def test_lists_what_could_not_be_read_and_then_the_problems_of_every_language_by_place
    missing = { "lib/till.txt" => "gone,lost: Is nowhere.\n", "sig/till.txt" => "" }

    assert_equal ["lib/b.txt: not valid UTF-8.", "lib/app.txt:1: void has", "lib/till.txt:1: gone has", "lib/till.txt:1: lost has"],
      whole(missing, LOST, unread: [UNREAD]).problems.map { |problem| problem.to_s[/.* has|.*/] }
  end

  def test_the_shortfall_counts_the_comments_of_every_language
    assert_equal "1 of 3 doc comments can't move, and this version moves the others only once it can", whole(TILL, LOST).shortfall.to_s
  end

  def test_the_shortfall_counts_problems_when_not_every_comment_was_read
    assert_equal "2 problems, and this version moves doc comments only once every problem is solved", whole(LOST, unread: [UNREAD]).shortfall.to_s
  end
end
