# frozen_string_literal: true

module Conveyance
  class Candidates < Data.define(:declarations, :homes)
    def nearest
      at_home = by_file.values_at(*homes).compact
      return at_home.dig(0, 0) if at_home.one?

      declarations.first if at_home.empty? && by_file.one?
    end

    def places = declarations.map(&:place)

    def reach = (one = nearest) ? [one.place] : places

    private def by_file = declarations.group_by { |declaration| declaration.place.file }
  end
end
