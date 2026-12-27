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

  def run_in(action)
    out = StringIO.new
    err = StringIO.new
    kinds = Conveyance::Kinds.new(all: [Conveyance::Doxygen::Kind.new])
    session = Conveyance::Session.new(console: Conveyance::Console.new(out:, err:), kinds:, current: @root, prompt: nil)
    status = Conveyance::Run.new(action:, move: Conveyance::CommandText.new(kinds: ["doxygen"], forms: {}, folder: ".", paths: []), quiet: false).answer(session)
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

  def test_the_kind_has_one_form
    kind = Conveyance::Doxygen::Kind.new

    assert_equal ["doxygen", "move { doxygen }", []], [kind.label, kind.example, kind.forms]
    assert_equal "Move the Doxygen comments in C and C++ source files onto the declarations in their headers?", kind.question
  end
end
