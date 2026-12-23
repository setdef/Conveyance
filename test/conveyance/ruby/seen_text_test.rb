# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

class SeenTextTest < Minitest::Test
  def assert_seen(seen, html) = assert_equal(seen, Conveyance::Ruby::SeenText.new(html:).to_s)

  def test_white_space_is_one_space_and_none_at_the_ends = assert_seen("<p>a b</p>", "\n<p>a\n  b</p>\n")

  def test_white_space_in_code_stays = assert_seen("<pre class=\"ruby\">a\n  b\n</pre> <p>c</p> <pre>d  e</pre>", "<pre class=\"ruby\">a\n  b\n</pre>\n<p>c</p>\n<pre>d  e</pre>")

  def test_the_two_kinds_of_labeled_list_are_alike
    assert_seen '<dl class="rdoc-list label-list"><dt>a</dt></dl>', "<dl class=\"rdoc-list note-list\"><dt>a\n</dt></dl>"
  end

  def test_a_break_has_nothing_after_it = assert_seen("a<br>b", "a<br>\nb")

  def test_quotation_marks_are_straight = assert_seen("'a' \"b\"", "\u2018a\u2019 \u201cb\u201d")
end
