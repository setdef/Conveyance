# frozen_string_literal: true

module Conveyance
  class Edit < Data.define(:place, :count, :lines)
    def make_in(text_lines, ending)
      index = place.line - 1
      text_lines.slice!(index, count)
      text_lines.insert(index, *lines.map { |line| line + ending })
    end

    def place_before(after)
      height = lines.size
      (after < place.down(height)) ? after : after.down(count - height)
    end
  end
end
