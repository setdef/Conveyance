# frozen_string_literal: true

module Conveyance
  class SourceText < Data.define(:text)
    def normalized = text.gsub("\r\n", "\n")

    def revise(edits)
      lines = text.lines
      edits.sort_by(&:place).reverse_each { |edit| edit.make_in(lines, ending) }
      lines.join
    end

    private def ending = text.include?("\r\n") ? "\r\n" : "\n"
  end
end
