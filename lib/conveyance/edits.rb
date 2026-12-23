# frozen_string_literal: true

module Conveyance
  class Edits
    attr_reader :by_file

    def initialize(edits)
      @by_file = edits.uniq.sort_by(&:place).group_by { |edit| edit.place.file }
    end

    def place_before(place)
      place.with(line: by_file.fetch(place.file, []).reduce(place.line) { |line, edit| edit.line_before(line) })
    end
  end
end
