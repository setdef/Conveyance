# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/js_comments"

class MovesJsCommentsTest < Minitest::Test
  JS = "/** Sells. */\nexport class Till {\n  /**\n   * Pays.\n   */\n  pay() {}\n}\n/** One. */ export const one = 1;\n"

  def test_reads_what_a_comment_says_without_its_margin
    lines = JS.lines

    assert_equal [1, 3, 1], [0, 2, 7].map { |index| Moves::JsComments.height(lines, index) }
    assert_equal ["/**\n", "* Pays.\n", "*/\n"], Moves::JsComments.said(lines[2, 3])
    assert_equal ["/** One. */\n"], Moves::JsComments.said(lines[7, 1])
    assert_empty Moves::JsComments.said([])
  end

  def test_takes_comments_out
    assert_equal "export class Till {\n  pay() {}\n}\n export const one = 1;\n", Moves::JsComments.without_comments(JS, [1, 3, 8])
    assert_equal JS, Moves::JsComments.without_comments(JS, [2, 99])
  end

  def test_a_comment_goes_above_the_directives_about_the_next_line
    lines = ["// Shop.\n", "// @ts-ignore\n", "/* oxlint-disable-next-line */\n", "pay(): void;\n"]

    assert_equal [2, 1], [Moves::JsComments.top(lines, 4), Moves::JsComments.top(lines, 1)]
  end
end
