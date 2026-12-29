# frozen_string_literal: true

require_relative "../test_helper"

class SlashCommentTest < Minitest::Test
  Words = Struct.new(:notice?, :directive?)

  def objections(notice: false, directive: false, snippet: false)
    Conveyance::SlashComment.new(words: Words.new(notice, directive), snippet:).objections.map { |parts| parts.join[/\A\w+ \w+ \w+ \w+/] }
  end

  def test_what_has_to_stay_beside_the_code_keeps_a_comment_there
    assert_equal ["has a license or"], objections(notice: true)
    assert_equal ["has a directive for"], objections(directive: true)
    assert_equal ["is in an SPDX"], objections(snippet: true)
    assert_equal ["has a license or", "has a directive for", "is in an SPDX"], objections(notice: true, directive: true, snippet: true)
    assert_empty objections
  end
end
