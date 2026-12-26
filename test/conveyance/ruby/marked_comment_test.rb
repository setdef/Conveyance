# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

class MarkedCommentTest < Minitest::Test
  FENCE = "```ruby\n# +Takes+ it:\ntill.pay\n\n  * 2\n= 4\n```"

  TABLE = "| Coin | Sum |\n|------|----:|\n| Cent | 1 |"

  def comment(text, format) = RDoc::Comment.new(text).tap { |comment| comment.format = format }

  def marked(text, format = "rdoc") = Conveyance::Ruby::MarkedComment.of(comment(text, format))

  def html(document) = Conveyance::Ruby::SeenText.new(html: document.accept(RDoc::Markup::ToHtml.new)).to_s

  # The comment moves as `markdown`, and RDoc prints that as Conveyance says that it
  # should print the comment.
  def assert_converts(markdown, text, format = "rdoc")
    marked = marked(text, format)

    assert_equal markdown, marked.to_markdown
    assert_equal html(comment(markdown, "markdown").parse), html(marked.to_document)
  end

  def assert_stays(text, format = "rdoc") = assert_converts(text, text, format)

  # RDoc prints the comment as it is, in its own markup.
  def assert_stays_text(text, format = "rdoc") = assert_equal(html(comment(text, format).parse), html(marked(text, format).to_document))

  def indent(text, width) = text.gsub(/\n(?=.)/, "\n#{' ' * width}")

  def test_a_fence_is_code_as_it_was_written
    %w[rdoc tomdoc rd].each do |format|
      assert_stays FENCE, format
      assert_stays "Pays:\n#{FENCE}\nThen.", format
      assert_stays "Pays:\n\n#{FENCE}\n\nThen.", format
    end
    assert_equal "<pre>$ a (\n\n\n  c</pre>", html(marked("```\n$ a (\n\n\n  c\n```").to_document)
  end

  def test_a_table_is_a_table_as_it_was_written
    %w[rdoc tomdoc rd].each do |format|
      assert_stays TABLE, format
      assert_stays "Coins:\n\n#{TABLE}\n\nThen.", format
    end
    assert_match(%r{\A<table role="table">.*<td>Cent</td> <td align="right">1</td>}, html(marked(TABLE).to_document))
  end

  def test_a_table_right_below_a_paragraph_is_set_apart
    assert_converts "Coins:\n\n#{TABLE}\n\nThen.", "Coins:\n#{TABLE}\nThen."
    assert_converts "#{FENCE}\n\n#{TABLE}\n\n#{FENCE}", "#{FENCE}\n#{TABLE}\n#{FENCE}"
  end

  def test_the_text_around_a_block_is_converted
    assert_converts "Takes `it`:\n#{FENCE}\nand **counts**\n`it`.", "Takes +it+:\n#{FENCE}\nand *counts*\n+it+."
  end

  def test_a_cell_is_converted_like_other_text
    assert_converts "| `nil` | **b** |\n|--|--|\n| \\*args, \\*rest | \\[a](b) |", "| +nil+ | *b* |\n|--|--|\n| *args, *rest | [a](b) |"
    assert_converts "| *a* | `b` |\n|--|--|\n| `c` | d |", "| ((*a*)) | (({b})) |\n|--|--|\n| (({c})) | d |", "rd"
    assert_converts "| `a` | b\n|--|--\n| c | d", "| (({a})) | b\n|--|--\n| c | d", "rd"
    assert_stays "| (({a})) | b |\n|--|--|\n| c | d |"
    assert_stays "```\n| (({a})) |\n```", "rd"
    assert_stays "| Till:: a | b |\n|--|--|\n| c | d |"
  end

  def test_a_cell_keeps_an_escaped_bar
    assert_stays "| a \\| b \\| c | d |\n|--|--|\n| e | f |"
    assert_converts "| a \\| b | `c\\|d` |\n|--|--|\n| e | f |", "| a \\| b | <tt>c\\|d</tt> |\n|--|--|\n| e | f |"
  end

  def test_a_block_in_an_item_is_indented_as_far_as_markdown_needs
    assert_converts "- one\n    #{indent(FENCE, 4)}\n    more\n- two", "- one\n  #{indent(FENCE, 2)}\n  more\n- two"
    assert_converts "1. one\n\n    #{indent(TABLE, 4)}\n\n2. two", "1. one\n   #{indent(TABLE, 3)}\n2. two"
    assert_converts "* one\n\n    - inner\n        #{indent(FENCE, 8)}\n* two", "* one\n  - inner\n    #{indent(FENCE, 4)}\n* two"
  end

  def test_a_block_that_starts_an_item_goes_on_the_line_of_its_mark
    assert_converts "* #{indent(FENCE, 4)}\n* two", "* #{indent(FENCE, 2)}\n* two"
    assert_converts "* #{indent(TABLE, 4)}\n\n* two", "* #{indent(TABLE, 2)}\n* two"
    assert_stays "10. #{indent(FENCE, 4)}"
    assert_converts "*  #{indent(FENCE, 4)}", "*  #{indent(FENCE, 3)}"
  end

  # RDoc's Markdown has no list with letters, so only what RDoc should print is known.
  def test_a_block_in_an_item_with_a_letter_is_code
    code = html(marked(FENCE).to_document)

    %w[a B].each do |letter|
      assert_includes html(marked("#{letter}. #{indent(FENCE, 3)}").to_document), code
      assert_includes html(marked("#{letter}. one\n   #{indent(FENCE, 3)}").to_document), code
    end
  end

  def test_a_block_below_a_list_is_set_apart
    assert_converts "* one\n\n#{FENCE}", "* one\n#{FENCE}"
  end

  def test_a_block_that_leaves_its_item_stays_text
    assert_stays_text "- one\n  | a | b |\n  |---|---|\n  | c | d |\n| e | f |"
    assert_stays_text "- one\n  ```\n  a\n- two\n  ```"
  end

  def test_an_indented_example_of_a_block_stays_an_example
    text = "Write:\n\n    #{indent(FENCE, 4)}\n\n#{FENCE}"

    assert_stays text
    assert_equal ["```ruby\n"], marked(text).to_document.parts.grep(RDoc::Markup::Verbatim).first.parts.first(1)
  end

  def test_a_block_where_markdown_cannot_have_one_stays_text
    assert_stays_text "rate:: The tax:\n       ```\n       a\n       ```"
    assert_stays_text "[rate] The tax:\n       ```\n       a\n       ```"
    assert_stays_text ">>>\n  Pays:\n  ```\n  a\n  ```"
  end

  def test_a_form_that_rdocs_markdown_does_not_read_stays_text
    ["~~~\na\n~~~", "````\na\n````", "````\n#{FENCE}\n````", "~~~\n#{TABLE}\n~~~", "```\n```", "```\na", "a\n```\nb\n````", "Or #{TABLE}", "x#{TABLE}", "Or. #{TABLE}", "Coin | Sum\n--- | ---\nCent | 1", "| a | b |\n|---|---|", "| a | b |\n| c | d |"].each { |text| assert_stays_text text }
  end

  def test_a_table_in_a_fence_stays_in_it
    assert_stays "```\n#{TABLE}\n```"
  end

  def test_a_comment_in_markdown_stays
    text = "Coin | Sum\n\n#{FENCE}\n| *a* |"

    assert_equal text, marked(text, "markdown").to_markdown
    assert_equal html(comment(text, "markdown").parse), html(marked(text, "markdown").to_document)
  end
end
