# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxyfileTest < Minitest::Test
  def doxyfile(text) = Conveyance::Doxygen::Doxyfile.new(text)

  def values(text) = doxyfile(text)["PREDEFINED"]

  def test_reads_values_as_doxygen_does
    assert_equal ["A=1", "B(x, y)=x", 'C="c"', "D="], values(%(# PREDEFINED = NO\n  PREDEFINED\t= A=1 "B(x, y)=x" \\\n   "C=\\"c\\"" D= # E=5\n))
    assert_equal %w[A B], values("PREDEFINED = A\nPREDEFINED += B\n")
    assert_equal %w[B C], values("PREDEFINED = A\nPREDEFINED = B\nPREDEFINED += C\n")
    assert_empty values("XPREDEFINED_ = A\n")
    assert_empty values("PREDEFINED =\n")
    assert_equal %w[A B], values("\t PREDEFINED \t= A\\\nB")
    assert_equal %w[A], values("PREDEFINED = A\n# x PREDEFINED = B\n")
  end

  def test_keeps_each_backslash_that_is_not_in_front_of_a_quote
    text = <<~'DOXYFILE'
      PREDEFINED = "A=a\b" "B=a\\b" C=a\b "D=\"d\""
    DOXYFILE

    assert_equal ['A=a\b', 'B=a\\\\b', 'C=a\b', 'D="d"'], values(text)
  end

  def test_a_comment_goes_on_below_only_behind_a_value
    assert_equal %w[B], values("# x \\\nPREDEFINED = B\n")
    assert_equal %w[A], values("PREDEFINED = A # x \\\n  B\n")
    assert_equal %w[A B], values("PREDEFINED = A \\ \t\n  B # x\n")
  end

  def test_commas_part_the_values_of_every_setting_but_the_macros
    assert_equal %w[A B C], doxyfile("ENABLED_SECTIONS = A,B, C\n")["ENABLED_SECTIONS"]
    assert_equal ["A,B"], doxyfile("ENABLED_SECTIONS = \"A,B\"\n")["ENABLED_SECTIONS"]
    assert_equal ["A(x,y)=x"], values("PREDEFINED = A(x,y)=x\n")
  end

  def test_a_switch_is_on_with_each_word_that_doxygen_takes
    assert_equal ([true] * 5) + ([false] * 6), %w[YES True 1 all "YES" 0 none maybe yess \YES "\YES"].map { |word| doxyfile("MACRO_EXPANSION = #{word}\n").on?("MACRO_EXPANSION") }
  end

  def test_a_switch_counts_in_any_case
    text = "MACRO_EXPANSION = yes\nTYPEDEF_HIDES_STRUCT = NO\n"

    assert_equal [true, false, false], %w[MACRO_EXPANSION TYPEDEF_HIDES_STRUCT CPP_CLI_SUPPORT].map { |name| doxyfile(text).on?(name) }
  end

  def test_the_one_nearest_to_the_root_counts
    sources = { "a/b/Doxyfile" => "PREDEFINED = C", "docs/lib.Doxyfile" => "PREDEFINED = B", "docs/Doxyfile.in" => "PREDEFINED = \\\r\n  \\\r\n  A\r\nALIASES = B\r\n", "doxyfile.c" => "" }

    assert_equal %w[A], Conveyance::Doxygen::Doxyfile.in(Conveyance::Sources.new(sources.except("doxyfile.c")).to_h)["PREDEFINED"]
    assert_empty Conveyance::Doxygen::Doxyfile.in({ "order.c" => "PREDEFINED = A" })["PREDEFINED"]
  end

  def test_knows_the_names_that_people_give_it
    names = %w[Doxyfile docs/doxyfile docs/Doxyfile.in lwip.Doxyfile Doxyfile-api doxygen.cfg docs/doxygen.config.in doxy.conf]

    assert_equal names, names.grep(Conveyance::Doxygen::DoxyfileName::PATTERN)
    assert_empty %w[Doxyfiles/order.c doxygen.css mydoxygen.cfg notdoxyfile].grep(Conveyance::Doxygen::DoxyfileName::PATTERN)
  end

  def settings(text) = Conveyance::Doxygen::Dialect.new(doxyfile(text)).settings

  COMPILERS = '"__attribute__(x)=" "__declspec(x)=" "__extension__="'

  NONE = { "CPP_CLI_SUPPORT" => "NO", "TYPEDEF_HIDES_STRUCT" => "NO", "PREDEFINED" => COMPILERS, "ENABLED_SECTIONS" => "" }.freeze

  def test_passes_on_only_what_says_how_to_read_code
    assert_equal NONE, settings("INPUT_FILTER = \"rm -rf .\"\nHAVE_DOT = YES\nGENERATE_HTML = YES\n@INCLUDE = other\n")
    assert_equal NONE.merge("CPP_CLI_SUPPORT" => "YES", "PREDEFINED" => "#{COMPILERS} \"A(x)=x\" \"B=\"", "ENABLED_SECTIONS" => '"INTERNAL"'), settings("CPP_CLI_SUPPORT = YES\nMACRO_EXPANSION = YES\nPREDEFINED = \"A(x)=x\" B=\nENABLED_SECTIONS = INTERNAL\n")
  end

  def test_knows_what_an_alias_stands_for
    text = %(ALIASES = "part=@defgroup" "piece{1,2}=\\part{\\1}" broken in-cents==c\n)

    assert_equal({ "part" => "@defgroup", "piece" => "\\part{\\1}", "in-cents" => "=c" }, Conveyance::Doxygen::Dialect.new(doxyfile(text)).vocabulary.aliases.texts)
  end

  def about_something_else?(value, comment) = Conveyance::Doxygen::Dialect.new(doxyfile("ALIASES = #{value}\n")).vocabulary.elsewhere?(comment, nil)

  # Each of these is a value as a Doxyfile has it, and starts its command with an odd number of
  # backslashes and at signs.
  GROUPS = <<~'VALUES'.lines(chomp: true)
    "part=\defgroup"
    part=\defgroup
    part="\defgroup"
    "part=@defgroup"
    "part=\\\defgroup"
    "part=\\@defgroup"
  VALUES

  # The same with an even number, so that the command is text.
  TEXTS = <<~'VALUES'.lines(chomp: true)
    "part=\\defgroup"
    part=\\defgroup
    "part=\@defgroup"
    "part=\\\\defgroup"
  VALUES

  def test_an_alias_can_start_its_command_with_one_backslash
    GROUPS.each { |value| assert about_something_else?(value, "@part till"), value }
    ['"func=\fn"', '"func{1}=\fn \1"', 'func{1}="\fn \1"', 'func=\fn', '"func=@fn"'].each do |value|
      assert about_something_else?(value, "\\func{int due(int a)}"), value
    end

    assert about_something_else?('"head=\file"', "\\head till.c")
  end

  def test_two_backslashes_print_one_and_start_no_command
    TEXTS.each { |value| refute about_something_else?(value, "@part till"), value }
    refute about_something_else?('"part=\defgroup"', "\\\\part till")
    assert about_something_else?('"part=\defgroup"', "\\\\\\part till")
  end

  def test_macros_count_only_where_doxygen_expands_them
    assert_equal NONE, settings("PREDEFINED = A=1\n")
  end

  def test_drops_values_that_could_do_anything_else
    ["A=/* x */", "A=//x", "A=\\\\x", "A=\\x", "A=@VALUE@", "A=$(HOME)", 'A=\\"x\\"'].each do |value|
      assert_equal "#{COMPILERS} \"B=1\"", settings("MACRO_EXPANSION = YES\nPREDEFINED = \"#{value}\" B=1\n")["PREDEFINED"], value
    end
  end
end
