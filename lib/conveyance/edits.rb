# frozen_string_literal: true

module Conveyance
  class Edits
    attr_reader :by_file

    def initialize(edits)
      @by_file = edits.uniq.sort_by(&:place).group_by { |edit| edit.place.file }
    end

    def place_before(after) = by_file.fetch(after.file, []).reduce(after) { |place, edit| edit.place_before(place) }
  end
end
