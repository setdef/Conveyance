# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Ending < Span
      def last? = after.strip.empty?

      def addition(lines)
        first, *rest = lines
        line = "#{before}#{text}#{after}".rstrip
        Edit.new(place:, count: 1, lines: ["#{line} #{first}", *rest.map { |more| margin + more }])
      end
    end
  end
end
