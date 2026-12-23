# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

class MarkdownTest < Minitest::Test
  def parse(text, format)
    comment = RDoc::Comment.new(text)
    comment.format = format
    comment.parse
  end

  def convert(rdoc) = Conveyance::Ruby::Markdown.from(parse(rdoc, "rdoc"))

  def html(document) = document.accept(RDoc::Markup::ToHtml.new).gsub(/\s+/, " ").gsub("<br> ", "<br>").sub("note-list", "label-list")

  # What RDoc prints for the Markdown is what it printed for the comment.
  def assert_same_reading(rdoc)
    markdown = convert(rdoc)

    assert_equal html(parse(rdoc, "rdoc")), html(parse(markdown, "markdown")), markdown
  end

  def assert_converts(markdown, rdoc)
    assert_equal markdown, convert(rdoc)
    assert_same_reading(rdoc)
  end

  def test_code_is_in_backticks
    assert_converts "Returns `nil` or `a b`.", "Returns +nil+ or <tt>a b</tt>."
  end

  def test_code_keeps_the_characters_markdown_reads_as_markup
    assert_converts "`2**63 - 1`, `__init__`, `-> (*) { }`, `<br>`, and `\\|`", "<tt>2**63 - 1</tt>, <tt>__init__</tt>, <tt>-> (*) { }</tt>, <tt>\\<br></tt>, and <tt>\\\\|</tt>"
  end

  def test_code_keeps_its_backslashes
    ["\\\\\\\\", "a\\\\\\\\b", "\\\\n", "\\\\\\*", "a\\\\\\\\\\\\\\\\b"].each { |code| assert_same_reading "Type <tt>#{code}</tt> now" }
  end

  def test_code_with_backticks_in_it_has_longer_ones_around_it
    assert_converts "Run ```a `b` ``c`` d```", "Run <tt>a `b` ``c`` d</tt>"
    assert_converts "`` `a` b ``", "<tt>`a` b</tt>"
    assert_converts "`` b `a` ``", "<tt>b `a`</tt>"
  end

  def test_code_that_is_only_a_space_stays_a_space
    assert_same_reading "<tt> </tt> (space)"
  end

  def test_code_keeps_its_spaces_where_lines_are_not_wrapped
    assert_converts "### About `a b`", "=== About <tt>a b</tt>"
    assert_same_reading "[<tt>new(:url, :tag)</tt>] a tag"
    assert_same_reading "<tt>new(:url, :tag)</tt>:: a tag"
  end

  def test_emphasis
    assert_converts "**bold** and *slanted* and ~~struck~~", "*bold* and _slanted_ and <s>struck</s>"
    assert_converts "**two *nested* words** and **a.b**", "<b>two <em>nested</em> words</b> and *a.b*"
  end

  def test_headings
    assert_converts "### Example\n\nText", "=== Example\nText"
  end

  def test_links
    assert_converts "[the guide](https://example.com/a_b) and [Till](rdoc-ref:Shop::Till)", "{the guide}[https://example.com/a_b] and Till[rdoc-ref:Shop::Till]"
    assert_converts "See rdoc-ref:Shop::Till.", "See rdoc-ref:Shop::Till."
  end

  def test_a_name_kept_from_linking_stays_plain
    assert_converts 'Not \\\\#total, nor \\\\Till, nor \\\\::new', 'Not \\#total, nor \\Till, nor \\::new'
  end

  def test_text_keeps_the_characters_markdown_reads_as_markup
    ["2 * 3 and a*b* and *", "_x and x_ and a_b", "__x__ and __x and x__ and a__b and \u00e9_a", "a `b c` d", "1 < 2 <div> </b> <!-- c -->", 'C:\\dir\\ and \\n', "see [^1] and [a](b) and [c]", "&lt; and &#169; and a & b"].each { |text| assert_same_reading text }
  end

  def test_text_that_markdown_reads_as_it_is_has_no_escapes
    text = "a_b costs 2 * 3 < 7 & [c] (d)"

    assert_converts text, text
  end

  def test_a_paragraph_that_starts_like_other_markup_stays_a_paragraph
    ["+ a", "- a", "#a", "> a", "12. a"].each do |start|
      paragraph = RDoc::Markup::Document.new(RDoc::Markup::Paragraph.new(start))

      assert_equal html(paragraph), html(parse(Conveyance::Ruby::Markdown.from(paragraph), "markdown"))
    end
    assert_converts "1.5 a", "1.5 a"
    assert_converts "It costs 2. Pay", "It costs 2. Pay"
  end

  def test_blocks_are_set_apart_by_blank_lines
    assert_converts "Example:\n\n    a = 1\n\n    b = 2\n\nThen:\n\n*   one\n*   two", "Example:\n  a = 1\n\n  b = 2\nThen:\n* one\n* two"
    assert_converts "a\n\n---\n\nb", "a\n---\nb"
    assert_converts "a\n\n> b\n\nc", "a\n>>>\n  b\nc"
    assert_converts "a\n\n## b\n\nc", "a\n== b\nc"
  end

  def test_a_comment_that_starts_with_code_keeps_its_indentation
    assert_converts "    till.pay\n\nPays.", "  till.pay\n\nPays."
  end

  def test_a_comment_that_ends_with_code_keeps_it
    assert_converts "Pays:\n\n    till.pay", "Pays:\n  till.pay"
    assert_converts "*   Pays:\n\n        till.pay", "* Pays:\n    till.pay"
  end

  def test_an_empty_comment_is_empty
    assert_converts "", ""
  end

  def test_lists
    assert_converts "1.  one\n2.  two\n\n    *   inner\n\n    more", "1. one\n2. two\n   * inner\n\n   more"
    assert_converts "rate\n:   The tax.\n\n`round`\n:   Whether to round.", "[rate] The tax.\n[+round+] Whether to round."
  end

  def test_lines_break_at_74_columns
    text = "#{'a ' * 50}\n\n* #{'b ' * 50}"

    assert_equal [73, 25, 0, 73, 33], convert(text).lines(chomp: true).map(&:size)
    assert_equal 74, convert("aa #{'a ' * 50}").lines(chomp: true).first.size
    assert_same_reading text
  end

  def test_a_word_longer_than_a_line_stays_whole
    url = "https://example.com/#{'a' * 80}"

    assert_converts "See\n#{url}\nnow.", "See #{url} now."
  end

  def test_code_stays_on_one_line
    code = "`#{'a ' * 40}b`"

    assert_equal ["Run", code, "now."], convert("Run <tt>#{code.delete('`')}</tt> now.").lines(chomp: true)
  end

  def test_a_line_never_starts_with_what_markdown_reads_as_a_block
    ["#a", "> a", ": a", "+ a", "- a", "=== a", "--- a", "2. a", "12. a", "<tt>``a</tt>"].each do |start|
      (66..75).each do |width|
        assert_same_reading "#{'x' * width} #{start}"
        assert_same_reading "* #{'x' * width} #{start}"
        assert_same_reading "#{'x' * width} #{start.delete_suffix(' a')}"
      end
    end
  end

  def test_a_line_starts_with_anything_else
    ["-a", "*a*", "=a", "2.5", "2) a", "a", "'a"].each do |start|
      assert_equal 2, convert("#{'x' * 74} #{start}").lines.size, start
    end
  end

  def test_a_line_never_breaks_beside_a_character_outside_ascii
    (66..75).each do |width|
      assert_same_reading "#{'x' * width} \u00b19 b"
      assert_same_reading "#{'x' * width}\u00b1 b c"
    end
  end

  def test_a_hard_break_stays
    assert_converts "a  \nb", "a<br>b"
  end
end
