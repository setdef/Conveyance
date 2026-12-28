# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Behind < Data.define(:above, :ending)
      def addition(lines)
        line = ending.line.rstrip
        first, *rest = lines
        Edit.new(place: ending.place, count: 1, lines: ["#{line} #{first}", *rest.map { |more| "#{line[/\A[ \t]*/]}#{more}" }])
      end

      def objections
        faults = above.objections
        return faults if faults.any? || ending.after.strip.empty?

        [["has a comment behind it, and its declaration at ", above.site.place, " has other code behind it. End a line with its declaration"]]
      end
    end
  end
end
