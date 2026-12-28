# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Above < Data.define(:site)
      def addition(lines) = site.addition(lines)

      def objections = site.behind_code? ? [["is declared behind other code at ", site.place, ". Start a line with its declaration"]] : []
    end
  end
end
