# frozen_string_literal: true

require_relative "../../doxygen"

class DoxygenKindTest < Minitest::Test
  def setup
    @root = File.realpath(Dir.mktmpdir)
  end

  def teardown = FileUtils.remove_entry(@root)

  def keep(file, text: "")
    FileUtils.mkdir_p(File.dirname(File.join(@root, file)))
    File.binwrite(File.join(@root, file), text)
  end

  def run_in(action, quiet: false, paths: [])
    out = StringIO.new
    err = StringIO.new
    kinds = Conveyance::Kinds.new(all: [Conveyance::Doxygen::Kind.new])
    session = Conveyance::Session.new(console: Conveyance::Console.new(out:, err:), kinds:, current: @root, prompt: nil)
    status = Conveyance::Run.new(action:, move: Conveyance::CommandText.new(kinds: ["doxygen"], forms: {}, folder: ".", paths:), quiet:).answer(session)
    [status, out.string, err.string]
  end

  def test_a_run_moves_the_comments_of_a_project_on_disk
    keep("Makefile")
    keep("src/till.c", text: "/** Pays. */\r\nint pay(int amount)\r\n{\r\n  return amount;\r\n}\r\n")
    keep("include/till.h", text: "int pay(int amount);\n")
    move = "src/till.c:1: pay -> include/till.h:1\n"

    assert_equal [1, move, "conveyance: 1 doc comment would move\n"], run_in("check")
    assert_equal [0, move, "conveyance: moved 1 doc comment\n"], run_in("move")
    assert_equal ["int pay(int amount)\r\n{\r\n  return amount;\r\n}\r\n", "/** Pays. */\nint pay(int amount);\n"], %w[src/till.c include/till.h].map { |file| File.binread(File.join(@root, file)) }
    assert_equal [0, "", "conveyance: every doc comment is on its declaration\n"], run_in("move")
    assert_equal %w[Makefile include src], Dir.children(@root).sort
  end

  # The project of issue #159.
  def vendored
    keep("Doxyfile", text: "RECURSIVE = YES\nEXCLUDE = vendor\n")
    keep("a.c", text: "/** Pays. */\nint pay(int a) { return a; }\n")
    keep("a.h", text: "int pay(int a);\n")
    keep("vendor/lib.c", text: "/** Zips. */\nint zip(int a) { return a; }\n")
    keep("vendor/lib.h", text: "int zip(int a);\n")
  end

  LEFT = "conveyance: 1 file with a doc comment stays as it is, since it's left out in Doxyfile\n"

  def test_a_run_says_which_files_the_doxyfile_leaves_out_without_changing_them
    vendored
    move = "a.c:1: pay -> a.h:1\n"

    assert_equal [1, move, "#{LEFT}conveyance: 1 doc comment would move\n"], run_in("check")
    assert_equal [1, move, ""], run_in("check", quiet: true)
    assert_equal [0, move, "#{LEFT}conveyance: 1 doc comment would move\n"], run_in("dry-run")
    assert_equal [0, move, "#{LEFT}conveyance: moved 1 doc comment\n"], run_in("move")
    assert_equal ["/** Zips. */\nint zip(int a) { return a; }\n", "int zip(int a);\n"], %w[vendor/lib.c vendor/lib.h].map { |file| File.read(File.join(@root, file)) }
    assert_equal [0, "", "#{LEFT}conveyance: no other doc comment has to move\n"], run_in("check")
    assert_equal [0, "", ""], run_in("check", quiet: true)
  end

  def test_a_run_about_some_files_says_so_only_of_those
    vendored

    assert_equal [1, "a.c:1: pay -> a.h:1\n", "conveyance: 1 doc comment would move\n"], run_in("check", paths: ["a.c"])
    assert_equal [0, "", "#{LEFT}conveyance: no other doc comment that --only names has to move\n"], run_in("check", paths: ["vendor"])
  end

  def test_the_last_line_is_still_how_a_stopped_run_ended
    vendored
    keep("a.h")

    assert_equal ["a.c:1: pay has no declaration. Declare it in a.h.\n", LEFT, "conveyance: changed no file: 1 of 1 doc comment can't move\n"], run_in("move").last.lines
  end

  # Pages from the headers and some examples say nothing about the other source files.
  def test_what_input_does_not_reach_moves
    keep("Doxyfile", text: "INPUT = include examples\n")
    keep("examples/shop.c", text: "int main(void) { return 0; }\n")
    keep("src/till.c", text: "/** Pays. */\nint pay(int a) { return a; }\n")
    keep("include/till.h", text: "int pay(int a);\n")

    assert_equal [1, "src/till.c:1: pay -> include/till.h:1\n", "conveyance: 1 doc comment would move\n"], run_in("check")
  end

  def test_a_header_that_is_left_out_keeps_the_comments_that_would_go_there
    keep("Doxyfile", text: "RECURSIVE = YES\nEXCLUDE = include\n")
    keep("src/till.c", text: "/** Pays. */\nint pay(int a) { return a; }\n")
    keep("include/till.h", text: "/** Pays, it says. */\nint pay(int a);\n")

    assert_equal [0, "", "#{LEFT}conveyance: no other doc comment has to move\n"], run_in("check")
  end

  def test_the_kind_has_one_form
    kind = Conveyance::Doxygen::Kind.new

    assert_equal ["doxygen", "move { doxygen }", []], [kind.label, kind.example, kind.forms]
    assert_equal "Move the Doxygen comments in C and C++ source files onto the declarations in their headers?", kind.question
  end
end
