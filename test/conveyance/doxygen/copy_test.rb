# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxygenCopyTest < Minitest::Test
  def file(text, aliases: {}) = Conveyance::Doxygen::CodeFile.new("till.c", text, 3, Conveyance::Doxygen::Vocabulary.new(aliases: Conveyance::Doxygen::Aliases.new(texts: aliases), banner: false))

  # The copy, with M for each mark.
  def copied(text, **)
    copied = file(text, **).copy

    assert_equal text.count("\n"), copied.count("\n"), "the copy has other lines"
    copied.gsub(/cvyb3n(\d+)e\. cvyd3n\1e/, "M")
  end

  def test_a_doc_comment_becomes_a_mark_on_as_many_lines
    assert_equal "/** M */ \n\n\nint a;", copied("/** Pays\n * now.\n */\nint a;")
    assert_equal "int a; /**< M */ \n\n", copied("int a; ///< Pays\n ///< now.\n")
  end

  def test_what_a_comment_says_that_it_is_about_is_all_that_the_copy_has_of_its_words
    {
"/** Pays \\p a.\n * @fn int pay(int a) */\nint a;" => "/** S \\fn int pay(int a) */ \n/** M */ \nint a;",
"/// \\fn int pay(int a,\n///  int b)\n/// Pays.\nint a;" => "/** S \\fn int pay(int a,  int b) */ \n\n/** M */ \nint a;",
"/** \\var int a */\n/** \\fn int \\\n * b(int) */\nint a;" => "/** S \\var int a */ \n/** S \\fn int  b(int) */ \n/** M */ /** M */ \nint a;",
}.each do |text, copy|
      assert_equal copy, copied(text).gsub(/cvyB3n(\d+)e\. cvyD3n\1e/, "S").gsub(/cvyP3n(\d+)e\. cvyP3n\1e/, "M")
    end
  end

  def test_no_character_in_what_a_comment_says_that_it_is_about_starts_a_command_or_ends_a_comment
    ["/// \\fn int pay(int */ a, \\include b, @c, # d, \"@e */\")", "/// \\fn int pay(int *\\/ a)", "/// \\fn int pay(/\\* a)", "/// \\fn int pay(/* a)"].each do |comment|
      copy = copied("#{comment}\nint a;")

      assert_match(%r{\A/\*\* \S+ \S+ \\fn int pay\([^\\@#]* \*/ /\*\* \S+ \S+ \*/ \nint a;\z}, copy)
      assert_equal 2, copy.scan("/*").size, copy
      assert_equal 2, copy.scan("*/").size, copy
    end
  end

  def test_what_is_no_documentation_leaves_no_word
    ["/* Pays. */", "// Pays.", "/** @file */", "/** \\include /etc/passwd\n * @file */", "/***/", "/**/", "/* a\n /** b */"].each { |comment| assert_match(/\A\s+int a;\z/, copied("#{comment} \nint a;")) }
  end

  def test_no_character_is_left_that_starts_a_command_or_a_comment
    assert_equal %(char *a = "_____file" "ab" "__" '_' '__'; int b = 1000; c), copied(%q(char *a = "/** @file" "ab" L"\"" '"' '\''; int b = 1'000; \@c))
    assert_match(/\Aa = "_b"?\nint c;\z/, copied("a = \"@b\nint c;"))
    refute_match(/[\\@]/, copied("@x \\y \"@\" u8R\"z(\\)z\" '@'\n"))
  end

  def test_a_raw_string_can_have_quotes_and_lines
    assert_equal %(a = "x_________x"\n;\nb;), copied(%(a = R"x("/**\n*/)x";\nb;))
  end

  def test_the_name_of_a_callback_type_in_a_header_is_one_of_a_variable
    assert_equal " void (*one)(int);", Conveyance::Doxygen::CodeFile.new("till.h", "typedef void (*one)(int);", 0, Conveyance::Doxygen::Vocabulary.new(aliases: Conveyance::Doxygen::Aliases.new(texts: {}), banner: false)).copy
  end

  def test_only_a_whole_word_is_in_front_of_a_raw_string
    assert_equal '"a"HOUR"__0_"; b', copied('"a"HOUR"(%0)"; b')
  end

  def test_only_definitions_are_left_of_directives
    text = "#include \"/etc/passwd\"\n  #  define PAY(x) \\\n  /** @file */ x\n#pragma once /* a\n b */\n#error don't\nint a;"

    assert_equal "\n  #  define PAY_as_macro\n\n\n\n\nint a;", copied(text)
  end

  def test_a_directive_can_be_behind_a_comment
    assert_equal " \n  # define PAY_as_macro\n \nint a;", copied("/* a */#include </etc/passwd>\n/* b */ # define PAY 1\n/* c */ #if 1\nint a;")
  end

  def test_a_directive_can_have_any_space
    assert_equal "#define  A_as_macro\n", copied("#define  A 1\n")
    assert_equal "\n", copied("#error # define A\n")
  end

  def test_what_only_looks_like_a_directive_is_none
    assert_equal "a include </etc/passwd> b", copied("a #include </etc/passwd> b")
  end

  def test_reads_every_branch_and_counts_the_braces_of_the_last
    assert_equal "\nint a() ;\n\nint b() {\n\n}", copied("#if A\nint a() {\n#else\nint b() {\n#endif\n}")
    assert_equal "\n;\n\n{ }\n\n}", copied("#ifdef A\n{\n#else\n{ }\n#endif\n}")
    assert_equal "{\n\n \n\n}\n", copied("{\n#ifdef A\n}\n#elif B\n}\n#endif")
    assert_equal "\n{\n\na;\n\n}\n", copied("#ifdef A\n{\n#endif\na;\n#ifdef A\n}\n#endif")
  end

  def test_reads_one_of_two_ways_to_write_part_of_a_statement
    assert_equal "\nLIB\n\n\n\nint a();", copied("#ifdef A\nLIB\n#else\nstatic\n#endif\nint a();")
    assert_equal "int a(\n\nint b\n\n\n\n);", copied("int a(\n#ifdef A\nint b\n#else\nint c\n#endif\n);")
    assert_equal "\nint a(\n\n\n\nint c);", copied("#ifdef A\nint a(\n#else\nint b(\n#endif\nint c);")
  end

  def test_an_empty_branch_is_no_way_to_write_part_of_a_statement
    assert_equal "int\n\n\na();\n", copied("int\n#if A\n#else\na();\n#endif")
  end

  def test_the_heads_of_a_function_are_apart
    assert_equal "\nint a(int b);\n\nint a(void)\n\n{ }", copied("#ifdef A\nint a(int b)\n#else\nint a(void)\n#endif\n{ }")
  end

  def test_leaves_out_what_is_off_on_every_computer
    assert_equal "\n\n\nb;\n\nc;", copied("#if 0\na; }\n#else\nb;\n#endif\nc;")
    assert_equal "\na;\n\n\n\nc;", copied("#if 1 // on\na;\n#else\nb; {\n#endif\nc;")
    assert_equal "\na;\n\n\n\nc;", copied("#if A\na;\n#elif 0 /* off */\nb; {\n#endif\nc;")
    assert_equal "\na;\n\nb;\n", copied("#if FALSE_ALARM\na;\n#elif 01\nb;\n#endif")
    assert_equal "\n\n\nb;\n", copied("#if  FALSE\na;\n#elif true\nb;\n#endif")
    assert_equal "\na;\n\nb;\n", copied("#ifdef A // if 0\na;\n#  elif  B\nb;\n#endif")
    assert_equal "\n\n", copied("  #  if 0\na;\n#endif")
    assert_equal "\na;\n\nb;\n\nc;\n", copied("#if A // if 0\na;\n#elif 0 || B\nb;\n#else\nc;\n#endif")
    assert_equal "\nint a() {\n\n\n\n}", copied("#if 1\nint a() {\n#else\nint b() {\n#endif\n}")
  end

  def test_a_branch_closes_what_it_opens
    assert_equal "\n{ a; }\n\n{ b; }\n", copied("#if A\n{ a; }\n#else\n{ b; }\n#endif")
  end

  def test_the_parts_of_a_list_are_whole_in_every_branch
    assert_equal "enum { a,\n\nb,\n\nc,\n\n}", copied("enum { a,\n#if A\nb,\n#else\nc,\n#endif\n}")
    assert_equal "enum { a, \n\nb, \n\nc,\n\n}", copied("enum { a, \n#if A\nb, \n#else\nc,\n#endif\n}")
    assert_equal "\npublic:\n\nprivate:\n\nint a;", copied("#if A\npublic:\n#else\nprivate:\n#endif\nint a;")
    assert_equal "\n\nint b();\n", copied("#if A\n#else\nint b();\n#endif")
  end

  def test_a_brace_can_be_closed_in_a_branch_inside_another
    assert_equal "a {\n\n\n \n\n\n}\n", copied("a {\n#if A\n#if B\n}\n#endif\n#else\n}\n#endif")
  end

  def test_a_comment_in_another_way_to_write_part_of_a_statement_has_no_mark
    assert_equal "\nstatic\n\n \n\n\nint a();", copied("#if A\nstatic\n#else\n/** A. */\nextern\n#endif\nint a();")
  end

  def test_a_branch_without_code_leaves_the_code_in_front_as_it_is
    assert_equal "\nstatic\n\n\n\n\n\nint x();", copied("#if A\nstatic\n#if B\n#endif\n#else\nextern\n#endif\nint x();")
    assert_equal "\nint a;\n\nstatic\n\n\n\n", copied("#if A\nint a;\n#if B\nstatic\n#endif\n#else\nx\n#endif")
  end

  def test_the_innermost_branch_turns_first
    assert_equal "\n\n\n\nc;\n\nd;\n\ne;", copied("#if A\n#if 0\nb;\n#else\nc;\n#endif\nd;\n#endif\ne;")
  end

  def test_branches_can_be_in_one_another
    text = "#if A\n#if B\nint a() {\n#else\nint b() {\n#endif\n#else\nint c() {\n#endif\n}\n/** D. */\nint d();"

    assert_equal "\n\nint a() ;\n\nint b() ;\n\n\nint c() {\n\n}\n/** M */ \nint d();", copied(text)
    assert_equal "\na;\n\n", copied("#endif\na;\n#else\n")
  end

  def test_keeps_what_says_where_documentation_is_hidden
    assert_equal "/** \\cond A || B */ \n/** \\endcond */ \n", copied("/** @cond A || B */\n/// \\endcond\n")
  end

  def test_a_brace_that_nothing_closes_hides_the_comments_below_it
    fault = assert_raises(Conveyance::FileError) { file("int a() { }\n\nint b() { {\n}\n/** C. */\nint c();\n").confirm }

    assert_equal "till.c:3: a { has no } in the branches that Conveyance reads, so Doxygen would take the comments below it for part of what it opens. Close it, or list the file under leave in Conveyance's settings.", fault.message
    assert_match(/\Atill\.c:1: /, assert_raises(Conveyance::FileError) { file("int b() {\n{\n/** C. */\n").confirm }.message)
    assert_raises(Conveyance::FileError) { file("int b() { /** C. */\n").confirm }
    ["/** B. */\nint b() {\n#if A\n{\n#else\n{\n#endif\n}\n}\n", "/** B. */\nint b() { {\n}\n", "int b() {\n"].each { |text| assert_nil file(text).confirm }
  end

  def comments(text, **) = file(text, **).comments

  def test_lines_below_one_another_are_one_comment
    assert_equal [[1, "A\nb"], [3, "C"], [5, "D"], [6, "E"], [7, "F"]], comments("/// A\n/// b\n//! C\n\n//! D\nint a; //! E\n/** F */\n").map { |comment| [comment.place.line, comment.words.to_s] }
  end

  def said(text, file: "till.cpp") = Conveyance::Doxygen::CodeFile.new(file, text, 0, Conveyance::Doxygen::Vocabulary.new(aliases: Conveyance::Doxygen::Aliases.new(texts: {}), banner: false)).comments.map { |comment| comment.words.to_s }

  def test_what_is_in_a_block_of_the_file_alone_has_no_mark
    ["int a() {", "int a() const noexcept {", "auto a() -> struct b {", "int a[] = {", "const Names A::names {", "struct a b(int c) {", "struct a {", "typedef enum {", "class A : public B {", "namespace a { int b() { if (c) {"].each { |text| assert_empty said("#{text}\n/// A.\nint a;\n"), text }
    ["namespace a {", "inline namespace a::b {", "extern \"C\" {", "SHOP_NAMESPACE {", "struct a { int b; };", "int a() { return 1; }"].each { |text| assert_equal ["A."], said("#{text}\n/// A.\nint a;\n"), text }
    ["struct a b() const {", "struct a &b() & {", "struct a b() const noexcept {", "struct a b = {"].each { |text| assert_empty said("#{text}\n/// A.\nint a;\n", file: "till.hpp"), text }
    ["struct a {", "struct a : b<c>, d {", "template <class T> class LIB a : b {", "enum class a {"].each { |text| assert_equal ["A."], said("#{text}\n/// A.\nint a;\n", file: "till.hpp"), text }
  end

  def test_a_comment_in_parentheses_is_on_a_parameter
    assert_equal [false, true, false], comments("/** A */ int a(/** B */ int b = c({ /** C */ })); /** D */ e").map { |comment| comment.surroundings.inside? }
  end

  def test_knows_which_comments_are_in_a_snippet_or_hidden
    text = "/// A\n\n// SPDX-SnippetBegin\n/// B\n// SPDX-SnippetEnd\n/** @cond X */\n/// C\n/** @endcond */\n/// D\n"
    assert_equal [false, true, false, false], comments(text).map { |comment| comment.surroundings.snippet? }
    assert_equal [false, false, true, false], comments(text).map { |comment| comment.surroundings.hidden? }
  end

  def test_a_notice_is_about_the_file_when_a_blank_line_or_a_directive_is_below_it
    notice = "/// Copyright 2026 A shop."

    ["#{notice}  \n  \nint a;", "#{notice}\n  #define B", "#{notice} \t", "#{notice}\n", "/** Copyright 2026 A shop. */ \t\n\nint a;"].each { |text| assert_empty comments(text), text }
    ["#{notice}\nint a;", "/** Copyright 2026 A shop. */ int a;\n\n"].each { |text| assert_equal 1, comments(text).size, text }
    assert_equal 2, comments("\n/// A\n").first.place.line
  end

  def test_an_alias_can_stand_for_one_that_stands_for_a_command
    assert_empty comments("/** @a{x} */", aliases: { "a" => "@b", "b" => "@c \\file" })
    assert_equal 1, comments("/** @a \\\\b */", aliases: { "a" => "@a @d", "b" => "@file" }).size
  end

  def test_what_a_comment_says_is_without_its_marks
    said = { "/**A*/" => "A", "/** A  \n *B\n */" => "A\nB", "/** A **/" => "A", "/// A \t\n///  B" => "A\n B", "/*!<A\n\t  *\tB*/" => "A\nB", "/** a*b */" => "a*b", "/// a */ b" => "a */ b", "/*!\n  A\n\tB" => "A\nB" }

    assert_equal said.values, (said.keys.map { |text| Conveyance::Doxygen::Words.in(text).to_s })
  end

  def test_commands_in_an_example_or_with_two_signs_are_text
    assert_equal 1, comments("/** A\n @code\n @file\n @endcode\n @verbatim @file @endverbatim B */").size
    assert_equal "/** M */ \n", copied("/** A \\\\cond, @@endcond. */\n")
    assert_empty comments("/** @fn int a() @var b */")
    assert_empty comments("/* A */ /// NOLINT\n/// clang-format off\n")
  end
end
