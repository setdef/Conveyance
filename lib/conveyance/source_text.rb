# frozen_string_literal: true

module Conveyance
  class SourceText < Data.define(:text)
    def normalized = text.gsub("\r\n", "\n")

    def revise(edits)
      # A byte order mark is on no line, so no edit takes it away.
      body = text.delete_prefix("\uFEFF")
      lines = body.lines
      edits.reverse_each { |edit| edit.make_in(lines, ending) }
      text.delete_suffix(body) + lines.join
    end

    private def ending = text.include?("\r\n") ? "\r\n" : "\n"
  end
end
