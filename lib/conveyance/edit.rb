# frozen_string_literal: true

module Conveyance
  class Edit < Data.define(:file, :line, :count, :lines)
    def make_in(text_lines, ending)
      index = line - 1
      text_lines.slice!(index, count)
      text_lines.insert(index, *lines.map { |line| line + ending })
    end
  end
end
