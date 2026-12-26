# frozen_string_literal: true

module Conveyance
  class Candidates < Data.define(:declarations, :home)
    def nearest = by_file.fetch(home) { by_file.one? ? declarations : [] }.first

    def places = declarations.map(&:place)

    def reach = (one = nearest) ? [one.place] : places

    private def by_file = declarations.group_by { |declaration| declaration.place.file }
  end
end
