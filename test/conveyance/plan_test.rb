# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../made_up_language"

class PlanTest < Minitest::Test
  def plan(files) = Conveyance::Plan.new(MadeUpLanguage.new, Conveyance::Sources.new(files))

  def changes(files) = plan(files).changes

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
    assert_equal ["lib/a.txt:1: pay -> sig/a.txt:1", "lib/a.txt:1: refund -> sig/a.txt:2"], moves(files)
  end

  def test_changes_no_file_while_there_is_a_choice_to_make
    plan = plan({ "lib/a.txt" => "pay: Takes 5%.\n", "sig/a.txt" => "pay\n" })

    assert_equal ["There is a %.", 1, [], {}], [plan.misreading, plan.moves.size, plan.problems, plan.changes]
  end

  def test_a_project_whose_comments_have_all_moved_has_nothing_to_do
    files = { "lib/a.txt" => "", "sig/a.txt" => "pay: Takes it.\n" }

    assert_equal [[], [], {}], [moves(files), problems(files), changes(files)]
  end

  def test_the_documentation_is_not_rendered_when_nothing_moves
    language = MadeUpLanguage.new
    def language.render(_sources) = raise("rendered")

    assert_empty Conveyance::Plan.new(language, Conveyance::Sources.new("sig/a.txt" => "pay: Takes it.\n")).problems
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

    assert_equal ["lib/a.txt:2: refund has no declaration. Declare it in sig/a.txt, then run conveyance again."], problems(files)
    assert_equal({}, changes(files))
  end

  def test_a_declaration_with_a_different_comment_stops_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay: Charges.\n" }

    assert_equal ["lib/a.txt:1: pay has a different comment on its declaration, sig/a.txt:1. Keep one of the two, then run conveyance again."], problems(files)
  end

  def test_two_different_comments_on_one_name_stop_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "pay: Charges.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/b.txt:1: pay has another comment at lib/a.txt:1. Keep one of the two, then run conveyance again."], problems(files)
  end

  def test_two_different_comments_for_one_declaration_stop_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "refund: Gives it back.\n", "sig/a.txt" => "pay,refund\n" }

    assert_equal ["lib/b.txt:1: refund gets a different comment at lib/a.txt:1 for the same declaration, sig/a.txt:1. Make the two the same, then run conveyance again."], problems(files)
  end

  def test_a_comment_that_another_takes_the_place_of_stops_every_move
    files = { "lib/a.txt" => "refund: Gives it back.\npay: Takes it.\ncount: Counts.\npay: Charges?\n", "sig/a.txt" => "pay\nrefund\ncount\n" }

    assert_equal ["lib/a.txt:4: pay has another comment at lib/a.txt:2. Keep one of the two, then run conveyance again."], problems(files)
  end

  def test_a_comment_that_is_read_twice_is_one_comment
    files = { "lib/a.txt" => "pay,pay: Takes it.\n", "sig/a.txt" => "pay\n" }

    assert_equal({ "lib/a.txt" => "", "sig/a.txt" => "pay: Takes it.\n" }, changes(files))
  end

  def test_two_comments_on_one_name_that_go_to_two_declarations_are_not_in_the_way
    files = { "lib/a.txt" => "pay: Takes ~5.\n", "lib/b.txt" => "pay: Takes ~5.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay would read differently in the documentation after the move. Write its comment in simpler markup, then run conveyance again."], problems(files)
  end

  def test_the_same_comment_on_one_name_in_two_places_stops_every_move
    files = { "lib/a.txt" => "pay: Takes it.\n", "lib/b.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/b.txt:1: pay has another comment at lib/a.txt:1. Keep one of the two, then run conveyance again."], problems(files)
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

    assert_equal ["lib/c.txt:1: pay is declared at sig/a.txt:1 and sig/b.txt:1. Keep one of them, or move it to sig/c.txt, then run conveyance again."], problems(files)
  end

  def test_a_name_declared_twice_in_one_file_goes_to_the_first
    files = { "lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\npay\n" }

    assert_equal ["lib/a.txt:1: pay -> sig/a.txt:1"], moves(files)
  end

  def test_shows_every_path_of_a_move_and_a_problem_from_another_folder
    moved = plan("lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n")
    unplaced = plan("lib/c.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n", "sig/b.txt" => "pay\n")

    assert_equal ["x/lib/a.txt:1: pay -> x/sig/a.txt:1"], moved.moves.map { it.line_from("x") }
    assert_equal ["x/lib/c.txt:1: pay is declared at x/sig/a.txt:1 and x/sig/b.txt:1. Keep one of them, or move it to x/sig/c.txt, then run conveyance again."], unplaced.problems.map { it.line_from("x") }
  end

  def test_every_problem_is_listed_by_file_and_then_by_line
    files = { "lib/b.txt" => "!Unreadable.\n", "lib/a.txt" => "#{"!Skipped.\n" * 9}pay: Takes it.\n" }

    assert_equal [*1..9].map { "lib/a.txt:#{it}: Skipped." } + ["lib/a.txt:10: pay has no declaration. Declare it in sig/a.txt, then run conveyance again.", "lib/b.txt:1: Unreadable."], problems(files)
  end

  def test_documentation_that_would_read_differently_stops_every_move
    files = { "lib/a.txt" => "pay: Takes ~5.\nrefund: Gives it back.\n", "sig/a.txt" => "pay\nrefund\n" }

    assert_equal ["lib/a.txt:1: pay would read differently in the documentation after the move. Write its comment in simpler markup, then run conveyance again."], problems(files)
    assert_equal({}, changes(files))
  end

  def test_an_entry_that_would_leave_the_documentation_stops_every_move
    files = { "lib/a.txt" => "pay: Hidden.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["lib/a.txt:1: pay would read differently in the documentation after the move. Write its comment in simpler markup, then run conveyance again."], problems(files)
  end

  def test_an_entry_that_would_join_the_documentation_stops_every_move
    files = { "lib/a.txt" => "pay: Doubled.\n", "sig/a.txt" => "pay\n" }

    assert_equal ["sig/a.txt:1: pay again would read differently in the documentation after the move. Write its comment in simpler markup, then run conveyance again."], problems(files)
  end

  def test_reads_the_files_once_when_the_documentation_stays_the_same
    language = CountedLanguage.new
    Conveyance::Plan.new(language, Conveyance::Sources.new("lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\n"))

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
    Conveyance::Plan.new(MadeUpLanguage.new, sources).changes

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
