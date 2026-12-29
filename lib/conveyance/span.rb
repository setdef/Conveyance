# frozen_string_literal: true

module Conveyance
  class Span < Data.define(:place, :before, :text, :after)
    def last_line = place.line + text.count("\n")

    def lines = text.gsub(/\n[ \t]{0,#{margin.size}}/, "\n").split("\n")

    def comment(names:, explained:, text:, homes:) = Comment.new(place:, names:, explained:, notice: "", text:, lines:, homes:, removal:, revealed: "")

    def removal = Edit.new(place:, count: text.lines.size, lines: [before.rstrip, margin + after.lstrip].grep(/\S/))

    private def margin = before[/[ \t]*/].to_s
  end
end
