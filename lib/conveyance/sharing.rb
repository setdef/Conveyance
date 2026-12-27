# frozen_string_literal: true

module Conveyance
  class Sharing
    def initialize(moved, before)
      names = moved.keys
      # A comment on a name without an entry has no declaration to share.
      @comments = before.slice(*names).to_h { |name, entry| [entry.place, moved.fetch(name)] }
      @places = before.except(*names).transform_values(&:place)
    end

    def problem(name)
      place = @places[name]
      @comments[place]&.problem(["is declared at ", place, ", which declares #{name} too, so #{name} would get its comment. Declare the two apart, or give them the same comment"])
    end
  end
end
