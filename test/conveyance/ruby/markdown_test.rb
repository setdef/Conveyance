# frozen_string_literal: true

require_relative "../../rdoc_page"

class MarkdownTest < Minitest::Test
  include RDocPage

  def convert(rdoc) = Conveyance::Ruby::Markdown.from(Conveyance::Ruby::MarkupParser.parse(rdoc))

  # What RDoc prints for the Markdown is what it printed for the comment.
  def assert_same_reading(rdoc)
    markdown = convert(rdoc)

    assert_equal html(parse(rdoc, "rdoc")), html(parse(markdown, "markdown")), markdown
  end

  # The Markdown is the comment as it was written.
  def assert_stays(rdoc) = assert_converts(rdoc, rdoc)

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
    assert_converts "Run ````a `b` ``c`` d````", "Run <tt>a `b` ``c`` d</tt>"
    assert_converts "`` `a` b ``", "<tt>`a` b</tt>"
    assert_converts "`` b `a` ``", "<tt>b `a`</tt>"
    assert_converts "`a``b`", "<tt>a``b</tt>"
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

  def test_a_heading_of_any_level_is_one
    assert_converts "###### Coins", "======= Coins"
    assert_converts "* ###### Coins", "* ========== Coins"
  end

  # RDoc prints an empty heading for it, and Markdown has none.
  def test_a_line_of_only_equals_signs_is_a_rule
    ["=", "=====", "=" * 20].each { |line| assert_equal "Till.\n\n---\n\nCoins.", convert("Till.\n#{line}\nCoins.") }
    assert_equal "* ---", convert("* =======")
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
    assert_converts "Example:\n\n    a = 1\n\n    b = 2\n\nThen:\n\n* one\n* two", "Example:\n  a = 1\n\n  b = 2\nThen:\n* one\n* two"
    assert_converts "a\n\n---\n\nb", "a\n---\nb"
    assert_converts "a\n\n> b\n\nc", "a\n>>>\n  b\nc"
    assert_converts "a\n\n## b\n\nc", "a\n== b\nc"
  end

  def test_a_comment_that_starts_with_code_keeps_its_indentation
    assert_converts "    till.pay\n\nPays.", "  till.pay\n\nPays."
  end

  def test_a_comment_that_ends_with_code_keeps_it
    assert_converts "Pays:\n\n    till.pay", "Pays:\n  till.pay"
    assert_converts "* Pays:\n\n        till.pay", "* Pays:\n    till.pay"
  end

  def test_an_empty_comment_is_empty
    assert_converts "", ""
  end

  def test_lists
    assert_converts "1. one\n2. two\n\n    * inner\n\n    more", "1. one\n2. two\n   * inner\n\n   more"
    assert_converts "rate\n:   The tax.\n\n`round`\n:   Whether to round.", "[rate] The tax.\n[+round+] Whether to round."
  end

  def test_a_paragraph_keeps_its_lines
    assert_stays "Takes the money,\nas a sum of #{'coins and ' * 20}notes,\nand counts it."
    assert_converts "Takes `it`,\nand **counts** `it`.", "Takes +it+,\nand *counts* +it+."
  end

  def test_yard_tags_keep_their_lines
    assert_stays "@param sum [Integer] the sum\n@param card [Card, nil] the card\n@return [Boolean] whether it worked"
    assert_stays "@param sums [Array<Integer>] the sums\n@return [Hash<Symbol, Array<B>>, Set<nil>]"
    assert_stays "@param sum [Hash<Symbol => Money::Sum>, Array<Hash{Symbol => String}>, Class<Till|Drawer>]"
  end

  def test_html_and_links_right_after_a_word_are_escaped
    ["a\\<b>c\\</b>", "a\\<br>", "a\\<!-- b -->", "A\\<B c>"].each { |text| assert_stays text }
    assert_converts "a\\<https://example.com>", "a<https://example.com>"
    assert_converts "a\\<Till@example.com>", "a<Till@example.com>"
  end

  def test_a_fence_and_a_table_in_forms_that_markdown_does_not_know_keep_their_lines
    assert_converts "\\`\\`\\`\\`ruby\ntill\n\\`\\`\\`\\`", "````ruby\ntill\n````"
    assert_converts "Coin | Sum\n\\:--- | ---\nCent | 1", "Coin | Sum\n:--- | ---\nCent | 1"
  end

  def test_a_list_keeps_its_lines_and_marks
    assert_stays "- one that\n  goes on\n- two"
    assert_stays "-   one that\n    goes on\n-   two"
    assert_stays "2. one\n10. two that\n    goes on"
    assert_converts "* one\n\n* two\n\n    more", "* one\n\n* two\n\n  more"
  end

  def test_a_list_in_a_list_stays_right_below_its_item
    assert_converts "* one\n    - inner\n        1. inmost\n    - next\n* two", "* one\n  - inner\n    1. inmost\n  - next\n* two"
    assert_converts "* one\n\n    - inner", "* one\n\n  - inner"
    assert_converts "* one\n    - inner\n\nThen.", "* one\n  - inner\n\nThen."
  end

  # RDoc would print the inner list twice.
  def test_a_list_in_a_list_that_has_a_blank_line_is_set_apart
    assert_converts "* one\n\n    - inner\n\n* two", "* one\n  - inner\n\n* two"
    assert_converts "* one\n\n    - inner\n\n    more\n* two", "* one\n  - inner\n  more\n* two"
    assert_converts "* one\n\n    - inner\n\n        - inmost\n* two:\n\n        code", "* one\n  - inner\n    - inmost\n* two:\n    code"
    assert_converts "* ## One\n    - inner\n* two", "* == One\n  - inner\n* two"
  end

  def test_an_item_that_starts_with_a_list_keeps_its_line
    assert_converts "* 1. one\n    2. two\n* three", "* 1. one\n  2. two\n* three"
  end

  def test_an_item_that_starts_with_a_heading_stays_below_the_one_above
    assert_converts "* one\n* ## Two", "* one\n* == Two"
  end

  def test_a_list_in_an_item_that_has_a_label_keeps_its_marks
    assert_includes convert("coins:: Any.\n\n        - cents"), "    - cents"
  end

  def test_an_item_that_starts_with_a_block_of_any_kind_keeps_its_label
    assert_equal "coins\n:   a. one\n\n    b. two", convert("coins::\n  a. one\n  b. two")
    ["coins::\n  cents::\n    one", "coins::\n  >>>\n    cents"].each { |text| assert_match(/\Acoins\n:   .*cents/, convert(text)) }
  end

  def test_a_list_below_a_heading_is_set_apart
    assert_converts "## Coins\n\n* one", "== Coins\n* one"
    assert_converts "a\n\n---\n\n* one", "a\n---\n* one"
  end

  # RDoc leaves these out of the page.
  def test_the_last_labels_of_a_list_stay_when_no_text_is_beside_them
    assert_equal "cash\n:   Coins.\n\ncard\n:   \n\n* debit", convert("cash:: Coins.\ncard::\n* debit")
    assert_equal "cash\n:   * coins\n\ncard\ncheck\n:   \n\n* debit", convert("[cash]\n  * coins\n[card]\n[check]\n\n* debit")
    ["cash::\n* debit", "cash::", "cash:: Coins.\ncard::", "cash:: Coins.\n* debit", "[cash] - Coins.\n    [card]\n1. debit", "* [cash]\ndebit", "* cash\n\n      [card]\n* debit"].each { |text| assert_equal text.scan(/\w+/), convert(text).scan(/\w+/) }
  end

  def test_a_text_right_below_a_label_is_that_labels
    assert_converts "a\n:   text", "[a]\ntext"
    assert_converts "cat\n:   text", "cat::\ntext"
  end

  def test_a_labeled_list_keeps_its_lines
    assert_converts "rate\n:   The tax\n    on it.\n\nround\n:   Whether to.\n\nThen.", "rate:: The tax\n       on it.\n\nround:: Whether to.\nThen."
  end

  def test_two_blank_lines_are_one
    assert_converts "a\n\nb", "a\n\n\n\nb"
  end

  def test_a_line_that_starts_like_another_block_is_escaped
    {
      "#a" => "\\#a",
      "> a" => "\\> a",
      ": a" => "\\: a",
      "+ a" => "\\+ a",
      "-" => "\\-",
      "--" => "\\--",
      "|--" => "\\|--",
      "[ab]: c" => "\\[ab]: c",
      "***" => "\\*\\*\\*",
    }.each do |line, escaped|
      assert_converts "x\n#{escaped}\nb", "x\n#{line}\nb"
      assert_converts "* x\n  #{escaped}\n  b", "* x\n  #{line}\n  b"
    end
  end

  def test_a_line_that_starts_with_anything_else_has_no_escape
    ["-a", "=a", "2.5", "2) a", "a", "'a", ":a", "|a|", "-- a", "[a] b"].each { |line| assert_stays "x #{line}\n#{line}\nb" unless line.start_with?("=", "[") }
    assert_stays "#a pays"
  end

  def test_a_line_break_that_rdoc_reads_differently_in_markdown_keeps_its_space
    assert_converts "The till&#32;\n\u2014 or the drawer&#32;\n\u2014 or both.", "The till\n\u2014 or the drawer\n\u2014 or both."
    assert_converts "5 *&#32;\n\u00b1 2".sub("*", "\\*"), "5 *\n\u00b1 2"
  end

  def test_a_line_break_that_no_space_goes_in_keeps_none
    assert_converts "\u7532\n\u4e59", "\u7532\n\u4e59"
    assert_converts "-  \u7532\n    \u4e59", "-  \u7532\n   \u4e59"
    assert_converts "a\n:   \u7532\n\u4e59", "a:: \u7532\n    \u4e59"
  end

  def test_code_keeps_its_lines_unless_one_would_start_a_block
    assert_converts "Run `a b\nc\nd` now.", "Run <tt>a b\nc\nd</tt> now."
    ["# b", "> b", "+ b", "-", "| b", ": b", "[b]: c", "\u4e59"].each { |line| assert_converts "Run `a #{line}` now.", "Run <tt>a\n#{line}</tt> now." }
    assert_equal "`a 2. b`", Conveyance::Ruby::Code.new(text: "a\v2. b").to_s
    assert_converts "Run `\u7532\u4e59` now.", "Run <tt>\u7532\n\u4e59</tt> now."
  end

  def test_a_link_keeps_its_lines
    assert_converts "See [the\nguide](https://example.com).", "See {the\nguide}[https://example.com]."
  end

  def test_a_hard_break_stays
    assert_stays "a<br>b<br>\nc\n<br>d"
  end

  def test_a_document_that_no_text_was_kept_for_has_the_usual_marks
    document = parse("- one\n- two\n\nThen:\n\n5. three", "rdoc")

    assert_equal "*   one\n*   two\n\nThen:\n\n1.  three", Conveyance::Ruby::Markdown.from(document)
  end

  # RDoc takes a letter with a period for the mark of a list, and its Markdown has none.
  def test_a_name_that_starts_with_an_initial_keeps_it
    assert_equal "R. E. Tarjan, Depth first\nsearch.", convert("R. E. Tarjan, Depth first\n      search.")
    assert_equal "1. P. Barth and\n   Arvind.\n2. S. Jones", convert("1. P. Barth and\n      Arvind.\n2. S. Jones")
    assert_equal "By\n\nP. Barth", convert("By\nP. Barth")
  end

  def test_a_list_with_letters_keeps_them
    assert_equal "a.  one that\ngoes on\n\nB. two", convert("a.  one that\n    goes on\nB. two")
    assert_equal "* one\n\n    c. two\n\n    d. three\n* four", convert("* one\n  c. two\n  d. three\n* four")
  end

  def test_what_is_in_an_item_with_a_letter_stays_below_it
    assert_equal "a. one\n\n- inner\n\n    code\n\nb.\n\n## Two", convert("a. one\n   - inner\n\n     code\nb. == Two")
  end
end
