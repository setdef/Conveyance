# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Fault
      def initialize(site, ending, behind:)
        @place = site.place
        @shared = site.behind_code?
        @open = behind && !ending.last?
      end

      def to_a
        return [["is declared behind other code at ", @place, ". Start a line with its declaration"]] if @shared

        @open ? [["has a comment behind it, and its declaration at ", @place, " has other code behind it. End a line with its declaration"]] : []
      end
    end
  end
end
