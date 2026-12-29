# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../new_texts"
require_relative "../made_up_language"

class PlanTest < Minitest::Test
  include NewTexts

  def plan(files) = Conveyance::Plan.new(MadeUpLanguage.new, Conveyance::Sources.new(files), left: NOTHING_LEFT)

  def changes(files) = new_texts(plan(files))

  def moves(files) = plan(files).moves.map(&:to_s)

  def problems(files) = plan(files).problems.map(&:to_s)

  def test_moves_a_comment_onto_the_declaration_with_its_name
    files = { "lib/a.txt" => "refund: Gives it back.\n", "sig/a.txt" => "pay\nrefund\n" }

    assert_equal({ "lib/a.txt" => "", "sig/a.txt" => "pay\nrefund: Gives it back.\n" }, changes(files))
  end

  def test_changes_the_signature_files_before_the_implementation
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "refund: Gives it back.\n", "sig/b.txt" => "refund\n", "sig/a.txt" => "pay\n" }

    assert_equal %w[sig sig lib lib], changes(files).keys.map { |file| File.dirname(file) }
  end

  def test_lists_each_move_by_where_the_comment_is_and_where_it_goes
    files = { "lib/a.txt" => "pay: Takes it.\nrefund: Gives it back.\n", "sig/a.txt" => "refund\npay\n" }

    assert_equal ["lib/a.txt:1: pay -> sig/a.txt:2", "lib/a.txt:2: refund -> sig/a.txt:1"], moves(files)
  end

  def test_a_comment_on_two_names_goes_onto_both_declarations
    files = { "lib/a.txt" => "pay,refund: Settles.\n", "sig/a.txt" => "pay\nrefund\n" }

    assert_equal({ "lib/a.txt" => "", "sig/a.txt" => "pay: Settles.\nrefund: Settles.\n" }, changes(files))
    assert_equal ["lib/a.txt:1: pay -> sig/a.txt:1\nlib/a.txt:1: refund -> sig/a.txt:2"], moves(files)
  end

  def test_a_project_whose_comments_have_all_moved_has_nothing_to_do
    files = { "lib/a.txt" => "", "sig/a.txt" => "pay: Takes it.\n" }

    assert_equal [[], [], {}], [moves(files), problems(files), changes(files)]
  end

  def test_stops_at_a_comment_that_the_language_cannot_take_away
    files = { "lib/a.txt" => "pay: Pinned. Keep.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay is pinned."], problems(files)
  end

  # The files that a run is about, as --only chooses them.
  Only = Data.define(:files) do
    def include?(file) = files.include?(file)
  end

  def only(*chosen, files:) = Conveyance::Plan.new(MadeUpLanguage.new, Conveyance::Sources.new(files), selection: Only.new(files: chosen), left: NOTHING_LEFT)

  SPREAD = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "refund: Gives it back.\n", "sig/a.txt" => "pay\n", "sig/c.txt" => "refund\n" }.freeze

  def test_a_comment_is_in_the_run_when_its_file_is
    assert_equal({ "sig/a.txt" => "pay: Takes it.\n", "lib/a.txt" => "" }, new_texts(only("lib/a.txt", files: SPREAD)))
  end

  def test_a_comment_is_in_the_run_when_its_declarations_file_is
    assert_equal ["lib/b.txt:1: refund -> sig/c.txt:1"], only("sig/c.txt", files: SPREAD).moves.map(&:to_s)
  end

  def test_no_comment_is_in_a_run_about_files_without_one
    plan = only("README.md", files: SPREAD)

    assert_equal [[], [], []], [plan.moves, plan.problems, plan.changes]
  end

  def test_a_comment_on_two_names_moves_whole
    files = { "lib/a.txt" => "pay,refund: Settles.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "refund\n" }

    assert_equal ["lib/a.txt:1: pay -> sig/a.txt:1\nlib/a.txt:1: refund -> sig/b.txt:1"], only("sig/b.txt", files:).moves.map(&:to_s)
  end

  def test_only_the_problems_of_the_comments_in_the_run_count
    files = SPREAD.merge("lib/d.txt" => "void: Voids it.\ncancel: Pinned. Keep.\n!unreadable\n", "sig/d.txt" => "cancel\n")
    plan = only("lib/a.txt", files:)

    assert_equal [[], ["sig/a.txt", "lib/a.txt"]], [plan.problems, new_texts(plan).keys]
    assert_equal ["lib/d.txt:1: void has no declaration. Declare it in sig/d.txt.", "lib/d.txt:3: unreadable"], only("lib/d.txt", files:).problems.map(&:to_s).reject { it.include?("pinned") }
  end

  def test_a_comment_in_the_run_that_the_language_cannot_take_away_stops_it
    files = SPREAD.merge("lib/d.txt" => "cancel: Pinned. Keep.\n", "sig/d.txt" => "cancel\n")

    assert_equal ["lib/d.txt:1: cancel is pinned."], only("sig/d.txt", files:).problems.map(&:to_s)
  end

  def test_a_problem_outside_does_not_keep_the_language_from_judging_those_inside
    files = { "lib/a.txt" => "!unreadable\n", "lib/d.txt" => "cancel: Pinned. Keep.\n", "sig/d.txt" => "cancel\n" }

    assert_equal ["lib/d.txt:1: cancel is pinned."], only("lib/d.txt", files:).problems.map(&:to_s)
  end

  def test_a_comment_is_in_the_run_when_one_of_the_files_that_declare_it_is
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/b.txt" => "pay\n", "sig/c.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay is declared at sig/b.txt:1 and sig/c.txt:1. Keep one of them, or move it to sig/a.txt."], only("sig/c.txt", files:).problems.map(&:to_s)
    assert_empty only("sig/a.txt", files:).problems
  end

  def test_a_comment_outside_that_wants_the_same_declaration_is_a_problem_of_the_one_inside
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "pay: Gives it.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/b.txt:1: pay has another comment at lib/a.txt:1. Keep one of the two."], only("lib/a.txt", files:).problems.map(&:to_s)
  end

  def test_a_comment_outside_with_another_name_on_the_same_declaration_is_a_problem_too
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "refund: Gives it.\n", "sig/a.txt" => "pay,refund\n" }

    assert_equal ["lib/b.txt:1: refund gets a different comment at lib/a.txt:1 for the same declaration, sig/a.txt:1. Make the two the same."], only("lib/a.txt", files:).problems.map(&:to_s)
  end

  def test_a_declaration_that_a_comment_does_not_go_onto_does_not_put_it_in_the_run
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "pay\n" }

    assert_empty only("sig/b.txt", files:).moves
  end

  def test_has_the_place_of_each_comment_of_the_run
    files = SPREAD.merge("lib/d.txt" => "void: Voids it.\n")

    assert_equal ["lib/d.txt:1"], only("lib/d.txt", files:).places.map(&:to_s)
  end

  def test_the_documentation_is_not_rendered_when_nothing_moves
    language = MadeUpLanguage.new
    def language.render(_sources) = raise("rendered")

    assert_empty Conveyance::Plan.new(language, Conveyance::Sources.new("sig/a.txt" => "pay: Takes it.\n"), left: NOTHING_LEFT).problems
  end

  def test_a_comment_already_on_its_declaration_only_leaves_the_implementation
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay: Takes it.\n" }

    assert_equal({ "lib/a.txt" => "" }, changes(files))
    assert_equal ["lib/a.txt:1: pay -> sig/a.txt:1"], moves(files)
  end

  def test_finishes_a_move_that_stopped_between_a_comments_two_names
    files = { "lib/a.txt" => "pay,refund: Settles.\n", "sig/a.txt" => "pay: Settles.\n", "sig/b.txt" => "refund\n" }

    assert_equal({ "lib/a.txt" => "", "sig/b.txt" => "refund: Settles.\n" }, changes(files))
  end

  def test_a_comment_with_no_declaration_stops_every_move
    files = { "lib/a.txt" => "pay: Takes it.\nrefund: Gives it back.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/a.txt:2: refund has no declaration. Declare it in sig/a.txt."], problems(files)
    assert_equal({}, changes(files))
  end

  def test_a_declaration_with_a_different_comment_stops_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay: Charges.\n" }

    assert_equal ["lib/a.txt:1: pay has a different comment on its declaration, sig/a.txt:1. Keep one of the two."], problems(files)
  end

  def test_says_nothing_more_about_a_name_whose_problem_the_language_explains
    files = { "lib/a.txt" => "pay,refund: Apart. By hand.\nvoid: Voids it.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay is apart.", "lib/a.txt:2: void has no declaration. Declare it in sig/a.txt."], problems(files)
  end

  def test_two_different_comments_on_one_name_stop_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "pay: Charges.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/b.txt:1: pay has another comment at lib/a.txt:1. Keep one of the two."], problems(files)
  end

  def test_two_different_comments_for_one_declaration_stop_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "refund: Gives it back.\n", "sig/a.txt" => "pay,refund\n" }

    assert_equal ["lib/b.txt:1: refund gets a different comment at lib/a.txt:1 for the same declaration, sig/a.txt:1. Make the two the same."], problems(files)
  end

  def test_a_comment_that_another_takes_the_place_of_stops_every_move
    files = { "lib/a.txt" => "refund: Gives it back.\npay: Takes it.\ncount: Counts.\npay: Charges?\n", "sig/a.txt" => "pay\nrefund\ncount\n" }

    assert_equal ["lib/a.txt:4: pay has another comment at lib/a.txt:2. Keep one of the two."], problems(files)
  end

  def test_a_comment_that_is_read_twice_is_one_comment
    files = { "lib/a.txt" => "pay,pay: Takes it.\n", "sig/a.txt" => "pay\n" }

    assert_equal({ "lib/a.txt" => "", "sig/a.txt" => "pay: Takes it.\n" }, changes(files))
  end

  def test_two_comments_on_one_name_that_go_to_two_declarations_are_not_in_the_way
    files = { "lib/a.txt" => "pay: Takes ~5.\n", "lib/b.txt" => "pay: Takes ~5.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."], problems(files)
  end

  def test_the_same_comment_on_one_name_in_two_places_stops_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/b.txt:1: pay has another comment at lib/a.txt:1. Keep one of the two."], problems(files)
  end

  def test_the_same_comment_on_two_names_of_a_declaration_moves_from_both
    files = { "lib/a.txt" => "pay: Settles.\n", "lib/b.txt" => "refund: Settles.\n", "sig/a.txt" => "pay,refund\n" }

    assert_equal({ "lib/a.txt" => "", "lib/b.txt" => "", "sig/a.txt" => "pay,refund: Settles.\n" }, changes(files))
  end

  def test_a_name_declared_twice_goes_to_the_signature_file_that_matches_the_comments
    files = { "lib/b.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "refund\npay\n" }

    assert_equal ["lib/b.txt:1: pay -> sig/b.txt:2"], moves(files)
  end

  def test_a_name_declared_in_two_other_files_has_no_one_place_to_go
    files = { "lib/c.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "pay\n" }

    assert_equal ["lib/c.txt:1: pay is declared at sig/a.txt:1 and sig/b.txt:1. Keep one of them, or move it to sig/c.txt."], problems(files)
  end

  def test_a_name_declared_twice_in_one_file_goes_to_the_first
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\npay\n" }

    assert_equal ["lib/a.txt:1: pay -> sig/a.txt:1"], moves(files)
  end

  def test_shows_every_path_of_a_move_and_a_problem_from_another_folder
    moved = plan("lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n")
    unplaced = plan("lib/c.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "pay\n")

    assert_equal ["x/lib/a.txt:1: pay -> x/sig/a.txt:1"], moved.moves.flat_map { it.lines_from("x") }
    assert_equal ["x/lib/c.txt:1: pay is declared at x/sig/a.txt:1 and x/sig/b.txt:1. Keep one of them, or move it to x/sig/c.txt."], unplaced.problems.map { it.line_from("x") }
  end

  def test_every_problem_is_listed_by_file_and_then_by_line
    files = { "lib/b.txt" => "!Unreadable.\n", "lib/a.txt" => "#{"!Skipped.\n" * 9}pay: Takes it.\n" }

    assert_equal [*1..9].map { "lib/a.txt:#{it}: Skipped." } + ["lib/a.txt:10: pay has no declaration. Declare it in sig/a.txt.", "lib/b.txt:1: Unreadable."], problems(files)
  end

  def test_documentation_that_would_read_differently_stops_every_move
    files = { "lib/a.txt" => "pay: Takes ~5.\nrefund: Gives it back.\n", "sig/a.txt" => "pay\nrefund\n" }

    assert_equal ["lib/a.txt:1: pay would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."], problems(files)
    assert_equal({}, changes(files))
  end

  def test_an_entry_that_would_leave_the_documentation_stops_every_move
    files = { "lib/a.txt" => "pay: Hidden.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."], problems(files)
  end

  def test_an_entry_that_would_join_the_documentation_stops_every_move
    files = { "lib/a.txt" => "pay: Doubled.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["sig/a.txt:1: pay again would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."], problems(files)
  end

  def test_reads_the_files_once_when_nothing_moves
    language = CountedLanguage.new
    Conveyance::Plan.new(language, Conveyance::Sources.new("lib/a.txt" => "", "sig/a.txt" => "pay\n"), left: NOTHING_LEFT)

    assert_equal 1, language.readings
  end

  # A language that counts how often it reads a project.
  class CountedLanguage < MadeUpLanguage
    attr_reader :readings

    def read(sources)
      @readings = @readings.to_i + 1
      super
    end
  end

  def test_revises_the_sources_once_for_each_side_of_the_comparison
    sources = CountedSources.new("lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n")
    Conveyance::Plan.new(MadeUpLanguage.new, sources, left: NOTHING_LEFT).changes

    assert_equal 2, sources.revisions
  end

  # Sources that count how often they are revised.
  class CountedSources < Conveyance::Sources
    attr_reader :revisions

    def revise(edits)
      @revisions = @revisions.to_i + 1
      super
    end
  end
end
