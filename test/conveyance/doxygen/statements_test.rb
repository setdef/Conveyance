# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"
require "timeout"

class DoxygenStatementsTest < Minitest::Test
  def all(text) = Conveyance::Doxygen::CodeFile.new("till.h", text, 0, Conveyance::Doxygen::Vocabulary.new(aliases: Conveyance::Doxygen::Aliases.new(texts: {}), banner: false)).statements.like(//)

  def codes(text) = all(text).map { |statement| statement.code.text }

  def test_takes_the_code_apart_at_semicolons_and_braces
    assert_equal ["int pay(int amount);", "struct till{", "int number;", "}", ";", "extern int a[2],b;"], codes("int  pay ( int\n amount ) ;\nstruct till {\n  int number; };\nextern int a[2], b;")
  end

  def test_what_is_in_parentheses_ends_nothing
    assert_equal ["int pay(till a={1},int b={2});", "int c;"], codes("int pay(till a = {1}, int b = { 2 });\nint c;\n")
  end

  def test_leaves_out_directives_labels_and_macros_that_start_a_part
    text = "#include <a.h>\nBEGIN_DECLS\nint a;\nclass Till {\npublic:\n  Till();\npublic slots:\n  void pay();\nprivate: int b;\n#define X int c;\nint d;\nLIB_API\nint e;\n"

    assert_equal ["int a;", "class Till{", "Till();", "void pay();", "int b;", "int d;", "int e;"], codes(text)
    assert_equal [3, 4, 6, 8, 9, 11, 13], all(text).map { |statement| statement.place.line }
  end

  def test_a_type_on_a_line_of_its_own_is_no_such_macro
    assert_equal ["APPEND_T append(int a);", "SEND int b;", "int c;", "extern\"C\"int d();"], codes("APPEND_T\nappend(int a);\nSEND\nint b;\nEXTERN_C_START\nint c;\nEND\nextern \"C\" int d();\n")
    assert_equal ["int a;"], codes("SHOP_API\n#include <a.h>\nint a;\n")
  end

  def test_a_macro_on_a_line_of_its_own_belongs_only_to_what_needs_it
    above = ["LIB_API\nint a;", "LIB_A\nLIB_B\nint a;", "BOOL\npay(int a);", "LIB(int)\npay(int a);", "class Till {\nBOOL\npay(int a);", "class Till {\n};\nLIB_API\nint a;", "class Till {\nTill\noperator+(int a);", "namespace shop {\nLIB_API\nint a;", "TEST(a)\n{"]
    apart = ["LIB_API\n\nint a;", "DECLARE_IT(a)\nint b;", "DECLARE_IT(a(b), c(d))\nint b;", "class Till : public Bank {\nQ_OBJECT\nTill(int a);", "class Till {\nclass Slip {\nQ_OBJECT\nSlip(int a);", "QT_BEGIN_NAMESPACE\nint b;", "class Till final : public Bank {\nQ_OBJECT\nint a;", "struct Till {\nQ_OBJECT\nQ_ENUM(A)\n~Till();", "class LIB_API shop::Till {\nQ_OBJECT\nTill(int a);"]

    assert_equal [above.map { |text| text.lines.grep(/\A[A-Z]/).first.strip }, apart.map { |text| text.lines.last.strip[/\A~?\w+/] }], [above, apart].map { |texts| texts.map { |text| codes(text).last[/\A~?\w+(?:\(int\)|\(a\))?/] } }
  end

  def test_a_parenthesis_that_nothing_closes_is_about_its_statement_alone
    assert_equal ["SHOP(int a;", "int b;"], codes("SHOP( int a;\nint b;\n")
  end

  def test_a_directive_inside_a_declaration_is_no_end
    assert_equal ["int pay(int a,int b);"], codes("int pay(int a\n#ifdef TIP\n, int b\n#endif\n);\n")
  end

  def test_a_long_table_takes_no_longer_for_each_value
    # Where each value took as long as all before it, this took a minute.
    found = Timeout.timeout(20) { codes("int a[] = {\n#{'0x1f, ' * 40_000}};\n") }

    assert_equal ["int a[]={", ";"], found
  end

  def test_a_comment_is_no_code
    assert_equal ["int a;", "int b;"], codes("/* int z; */ int /* c */ a; // int y;\nint b;\n")
  end

  # A comment with `lines` on the statement that has `word`, which is on `line`.
  def with_comment(text, line, word, *lines)
    edit = Conveyance::Doxygen::CodeFile.new("till.h", text, 0, Conveyance::Doxygen::Vocabulary.new(aliases: Conveyance::Doxygen::Aliases.new(texts: {}), banner: false)).statements.of(line, word).room(lines).addition(lines)
    Conveyance::Sources.new("till.h" => text).revise(Conveyance::Edits.new([edit]))["till.h"]
  end

  def test_a_comment_goes_above_or_behind
    text = "  int a; // One.\n\n  int\n  pay(int b,\n    int c);\n"

    assert_equal text.sub("  int\n", "  /// Pays.\n  int\n"), with_comment(text, 4, "pay", "/// Pays.")
    assert_equal text.sub("// One.\n", "// One. ///< A,\n  ///< and so on.\n"), with_comment(text, 1, "a", "///< A,", "///< and so on.")
    assert_equal text.sub("int c);\n", "int c); /**< Pays. */\n"), with_comment(text, 4, "pay", "/**< Pays. */")
  end

  def test_a_comment_goes_below_the_directives_in_front_of_a_declaration
    text = "#ifdef _WIN32\nextern\n#endif\nint pay(int a);\n"

    assert_equal text.sub("int pay", "/// Pays.\nint pay"), with_comment(text, 4, "pay", "/// Pays.")
  end

  def test_the_signs_in_a_string_move_nothing
    text = "const char *a = \"((;;é\";\n  int pay(int b);\n"

    assert_equal text.sub("  int", "  /// Pays.\n  int"), with_comment(text, 2, "pay", "/// Pays.")
  end

  def test_a_word_that_a_macro_makes_has_its_line
    text = "  DECLARE(pay)\n\t DECLARE(refund)\n  int a;\n"

    assert_equal "  DECLARE(pay)\n\t /// Gives back.\n\t DECLARE(refund)\n  int a;\n", with_comment(text, 2, "do_refund", "/// Gives back.")
    assert_equal "  DECLARE(pay) ///< Pays.\n\t DECLARE(refund)\n  int a;\n", with_comment(text, 1, "do_pay", "///< Pays.")
  end

  def test_a_comment_goes_above_every_directive_about_the_next_line
    text = "// NOLINTNEXTLINE\n/* cppcheck-suppress x */\n// coverity[y]\nint a;\n"

    assert_equal "/// A.\n#{text}", with_comment(text, 4, "a", "/// A.")
    assert_equal "int b; // NOLINTNEXTLINE\n/// A.\nint a;\n", with_comment("int b; // NOLINTNEXTLINE\nint a;\n", 2, "a", "/// A.")
    assert_equal "  /// A.\n  // See NOLINTNEXTLINE\n  int a;\n", with_comment("  // See NOLINTNEXTLINE\n  int a;\n", 2, "a", "/// A.")
    assert_equal "// NOLINT\n/// A.\nint a;\n", with_comment("// NOLINT\nint a;\n", 2, "a", "/// A.")
  end
end
