# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxygenTightCodeTest < Minitest::Test
  def code(text) = Conveyance::Doxygen::TightCode.of(text)

  # Whether two functions can have the same parameters.
  def alike?(one, other) = code("int pay(#{one})").parameters("pay").alike?(code("int pay(#{other});").parameters("pay"))

  def test_parameters_are_alike_whatever_their_names_are
    assert alike?("int a, const char *b", "int, const char *name")
    assert alike?("", "")
    assert alike?("void (*f)(int), int a[2]", "void (*callback)(int), int b[2]")
    assert alike?("int a, bool b", "int amount = 50, bool now = 1 == 2")
    assert alike?("void (*f)(int), int a[10]", "void (*)(int), int[10]")
  end

  def test_parameters_of_other_types_or_another_number_are_not
    refute alike?("int a", "double a")
    refute alike?("int a", "int a, int b")
    refute alike?("int a, int b", "int a")
    refute alike?("void (*f)(int)", "void (*f)(double)")
    refute alike?("one *f", "two *f")
    refute alike?("int a[2]", "int a[3]")
  end

  def test_space_counts_only_between_two_words
    assert_equal "unsigned int pay(int a,char*b)", code("  unsigned   int  pay (  int\n\n a ,  char  *  b  )  ").text
  end

  def test_only_a_function_has_parameters
    assert_nil code("int pay;").parameters("pay")
    assert_nil code("int repay(int a);").parameters("pay")
    refute_nil code("bool operator ==(int a);").parameters("operator==")
  end

  def test_knows_a_member_that_is_defined_outside_of_its_class
    members = { "int Till::pay(int a) {" => "Till::pay", "shop::Till<int>::~Till() {" => "shop::Till<int>::~Till", "Till &Till::operator +=(int a) {" => "Till::operator+=" }

    assert_equal members.values, members.keys.map { |text| Conveyance::Doxygen::CommentedCode.new(code: code(text)).member }
    assert_equal [nil, nil, nil], ["int pay(int a) {", "int a = Till::pay(1);", "int Till::paid;"].map { |text| Conveyance::Doxygen::CommentedCode.new(code: code(text)).member }
  end

  # The code of `texts` that the pattern `role` of `word` matches.
  def matching(role, word, *texts) = texts.select { |text| code(text).match?(Conveyance::Doxygen::Pattern.new(word).public_send(role)) }

  def test_a_declaration_gives_the_name_a_type
    declared = ["int pay(int a);", "extern int pay;", "std::vector<int> pay();", "char *pay(void);", "int pay[2];", "LIB(int) pay();"]

    assert_equal declared, matching(:declaration, "pay", *declared, "pay(1);", "return pay(1);", "a = pay(1);", "int repay();", "int payer();", "int a(int pay);")
    assert_equal ["bool operator==(int a);"], matching(:declaration, "operator ==", "bool operator==(int a);", "bool operator!=(int a);")
  end

  def test_a_namespace_can_be_opened_by_its_full_name
    opened = ["namespace shop {", "inline namespace shop {", "namespace big::shop {"]

    assert_equal opened, matching(:namespace, "big::shop", *opened, "namespace workshop {", "using namespace shop;", "namespace shops {", "namespace a = shop;")
  end

  def statement(text) = Conveyance::Doxygen::CodeFile.new("till.h", text, 0, Conveyance::Doxygen::Vocabulary.new(aliases: Conveyance::Doxygen::Aliases.new(texts: {}))).statements.like(/pay/).first

  def objections(text, comment) = statement(text).room([comment]).objections.map { |parts| parts.map(&:to_s).join }

  def test_a_comment_needs_a_place_on_the_line
    above = "/// Pays."
    behind = "///< Pays."

    assert_empty objections("  int pay; int b;", above)
    assert_empty objections("  int pay; ", behind)
    assert_equal ["is declared behind other code at till.h:1. Start a line with its declaration"], objections("int b; int pay;", above)
    assert_equal ["has a comment behind it, and its declaration at till.h:1 has other code behind it. End a line with its declaration"], objections("int pay; int b;", behind)
  end
end
