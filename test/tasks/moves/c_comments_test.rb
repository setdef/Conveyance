# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/c_comments"

class MovesCCommentsTest < Minitest::Test
  C = <<~C
    /**********//**
     * Pays.
     **********/
    int pay(void);
    //////////
    /// Refunds.
    //////////
    int refund(void);
    int sum; ///< In cents. // Not a second one.
    /*! Sells. */
    template <class T>
    class Till : public Drawer { // { opens;
    };
  C

  def height(line) = Moves::CComments.height(C.lines, line - 1)

  def test_finds_where_a_comment_ends
    assert_equal [3, 3, 1, 1], [1, 5, 9, 10].map { |line| height(line) }
    assert_equal 2, Moves::CComments.height(["/** Never closed.\n", "int x;\n"], 0)
  end

  def test_reads_what_a_comment_says_without_its_margin_or_the_code_in_front
    lines = C.lines

    assert_equal ["/**********/\n", "/**\n", "* Pays.\n", "**********/\n"], Moves::CComments.said(lines[0, 3])
    assert_equal ["///< In cents. // Not a second one.\n"], Moves::CComments.said(lines[8, 1])
    assert_empty Moves::CComments.said(["x = 1; /* a note */ // another\n"])
  end

  def test_takes_comments_out_and_keeps_the_code
    bare = "int pay(void);\nint refund(void);\nint sum; \ntemplate <class T>\nclass Till : public Drawer { // { opens;\n};\n"

    assert_equal bare, Moves::CComments.without_comments(C, [1, 5, 9, 10])
    assert_equal C, Moves::CComments.without_comments(C, [4, 99])
  end

  def test_reads_a_declaration_to_its_end_or_its_body
    lines = C.lines

    assert_equal "template <class T>\nclass Till : public Drawer { // { opens;\n", Moves::CComments.declaration(lines, 11)
    assert_equal "int sum; ///< In cents. // Not a second one.\n", Moves::CComments.declaration(lines, 9)
    assert_equal "int\n", Moves::CComments.declaration(["int\n", "x\n"], 1)
  end

  def test_tells_whether_a_declaration_can_be_of_a_name
    { "shop::Till::pay" => "void pay();", "shop::Till::~Till" => "~Till();", "shop::operator==" => "bool operator==(Till);", "Till" => "class Till {" }.each do |name, declaration|
      assert Moves::CComments.declares?(declaration, name), name
      refute Moves::CComments.declares?("void refund();", name), name
    end
    assert_equal 0, Moves::CComments.top([], 0)
  end
end
