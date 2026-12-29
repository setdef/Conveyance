# frozen_string_literal: true

module Conveyance
  class Candidates < Data.define(:declarations, :homes)
    def settle(claim)
      declaration = nearest
      declaration ? Landing.new(claim:, declaration:) : Unsettled.new(claim:, candidates: self)
    end

    def places = declarations.map(&:place)

    def at_home? = at_home.any?

    private def nearest
      counted = at_home.empty? ? by_file.values : at_home
      counted.dig(0, 0) if counted.one?
    end

    private def at_home = by_file.values_at(*homes).compact

    private def by_file = declarations.group_by { |declaration| declaration.place.file }
  end
end
