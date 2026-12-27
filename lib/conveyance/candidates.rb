# frozen_string_literal: true

module Conveyance
  class Candidates < Data.define(:declarations, :homes)
    def nearest
      counted = at_home.empty? ? by_file.values : at_home
      counted.dig(0, 0) if counted.one?
    end

    def places = declarations.map(&:place)

    def several_at_home? = at_home.size > 1

    private def at_home = by_file.values_at(*homes).compact

    def reach = (one = nearest) ? [one.place] : places

    private def by_file = declarations.group_by { |declaration| declaration.place.file }
  end
end
