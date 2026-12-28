# frozen_string_literal: true

require_relative "run_test"

# Runs about two kinds of comment in one project. The files of the second end in .web.
class TwoKindsTest < Minitest::Test
  SETTINGS = "move {\n    rdoc as=written\n    jsdoc\n}\n"

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    keep("lib/a.txt" => "pay: Takes it.\n", "sig/a.txt" => "pay\nrefund\n", "lib/b.web" => "pay: Opens.\n", "sig/b.web" => "pay\n", "lib/c.txt" => "refund: Gives it back.\n", "src/.keep" => "")
    @web = MadeUpLanguage.new(layout: RunTest::Other::LAYOUT)
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(files)
    files.each do |file, text|
      path = File.join(@root, file)
      FileUtils.mkdir_p(File.dirname(path))
      File.binwrite(path, text)
    end
  end

  def texts = %w[lib/a.txt lib/b.web lib/c.txt sig/a.txt sig/b.web].map { |file| File.binread(File.join(@root, file)) }

  # The status and both streams of a run.
  def run_in(action = "move", kinds: [], forms: {}, paths: [], quiet: false)
    out = StringIO.new
    err = StringIO.new
    @kind = RunTest::Kind.new(MadeUpLanguage.new)
    session = Conveyance::Session.new(console: Conveyance::Console.new(out:, err:), kinds: Conveyance::Kinds.new(all: [@kind, RunTest::Other.new(@web)]), current: @root, prompt: nil)
    status = Conveyance::Run.new(action:, move: Conveyance::CommandText.new(kinds:, forms:, folder: ".", paths:), quiet:).answer(session)
    [status, out.string, err.string]
  end

  def run_by_settings(...)
    keep(".config/conveyance/config.kdl" => SETTINGS)
    run_in(...)
  end

  def said(text) = "conveyance: #{text}\n"

  MOVES = <<~LINES
    lib/a.txt:1: pay -> sig/a.txt:1
    lib/b.web:1: pay -> sig/b.web:1
    lib/c.txt:1: refund -> sig/a.txt:2
  LINES

  def test_one_run_moves_both_and_prints_one_sorted_list
    assert_equal [0, MOVES, said("moved 3 doc comments")], run_by_settings
    assert_equal ["", "", "", "pay: Takes it.\nrefund: Gives it back.\n", "pay: Opens.\n"], texts
    assert_equal ["written"], @kind.asked
    assert_equal [0, "", said("every doc comment is on its declaration")], run_in("check")
  end

  def test_a_check_counts_both
    assert_equal [1, MOVES, said("3 doc comments would move")], run_in("check", kinds: %w[jsdoc rdoc], forms: { "rdoc" => "markdown" })
    assert_equal ["markdown"], @kind.asked
  end

  def test_a_kind_on_the_command_line_leaves_the_other_alone
    def @web.read(_sources) = raise("read")

    assert_equal [1, MOVES.lines.values_at(0, 2).join, said("2 doc comments would move")], run_by_settings("check", kinds: ["rdoc"])
  end

  def test_only_names_files_of_either
    assert_equal [1, MOVES.lines.drop(1).join], run_by_settings("check", paths: ["lib/b.web", "lib/c.txt"]).first(2)
  end

  def test_a_problem_in_either_stops_both_and_every_problem_is_listed
    keep("lib/b.web" => "gone: Opens.\n")
    before = texts

    assert_equal [2, "", "lib/b.web:1: gone has no declaration. Declare it in sig/b.web.\n#{said("changed no file: 1 of 3 doc comments can't move, and this version moves the others only once it can")}"], run_by_settings
    keep("lib/c.txt" => "lost: Gives it back.\n")

    assert_equal ["lib/b.web:1: gone has no declaration. Declare it in sig/b.web.", "lib/c.txt:1: lost has no declaration. Declare it in sig/c.txt.", said("changed no file: 2 of 3 doc comments can't move, and this version moves the others only once they can").chomp], run_in[2].lines(chomp: true)
    assert_equal before.values_at(0, 1, 3, 4), texts.values_at(0, 1, 3, 4)
  end

  def test_a_file_that_cannot_be_read_in_either_hides_no_problem_in_the_other
    keep("lib/a.txt" => "na\xEFve", "lib/b.web" => "gone: Opens.\n")

    assert_equal [2, "", <<~LINES], run_by_settings
      lib/a.txt: not valid UTF-8. Save it as UTF-8.
      lib/b.web:1: gone has no declaration. Declare it in sig/b.web.
      conveyance: changed no file: 2 problems, and this version moves doc comments only once every problem is solved
    LINES
  end

  def test_a_program_that_is_not_there_hides_no_problem_of_the_other
    def @web.read(_sources) = raise(Conveyance::Unready, "there is no Node.js. Install it")
    keep("lib/c.txt" => "lost: Gives it back.\n")
    missing = said("there is no Node.js. Install it")
    problem = "lib/c.txt:1: lost has no declaration. Declare it in sig/c.txt.\n"

    assert_equal [2, "", "#{missing}#{problem}#{said('changed no file: 2 problems, and this version moves doc comments only once every problem is solved')}"], run_by_settings
    assert_equal [2, "", missing + problem], run_in("check", quiet: true)
    assert_equal [2, "", "#{missing}#{said('changed no file: 1 problem, and this version moves doc comments only once every problem is solved')}"], run_in(kinds: ["jsdoc"])
  end

  def test_a_file_saved_during_the_run_stops_both
    @web = RunTest::Saving.new(File.join(@root, "lib/b.web"), layout: RunTest::Other::LAYOUT)

    status, moves, error = run_by_settings

    assert_equal [2, "", "lib/b.web: changed after Conveyance read it. Check the change.\n#{said('changed no file: 1 problem')}"], [status, moves, error]
    assert_equal ["pay: Takes it.\n", "saved\n", "refund: Gives it back.\n", "pay\nrefund\n", "pay\n"], texts
  end

  def test_kinds_on_the_command_line_need_a_folder_that_is_a_root_for_each
    FileUtils.remove_entry(File.join(@root, "src"))
    forms = { "rdoc" => "markdown" }

    assert_equal [2, "", said("the current folder isn't a project's root, which has .config/conveyance/config.kdl, or src/. Go to the root, or give it with -C")], run_in(kinds: %w[rdoc jsdoc], forms:)
    assert_equal 1, run_in("check", kinds: ["rdoc"], forms:).first
  end

  def test_a_kind_that_the_settings_do_not_list_stops_both
    keep(".config/conveyance/config.kdl" => "move { rdoc as=markdown }")

    assert_equal [2, "", said(".config/conveyance/config.kdl: nothing in it says to move jsdoc, such as move { jsdoc }.")], run_in(kinds: %w[rdoc jsdoc])
  end
end
