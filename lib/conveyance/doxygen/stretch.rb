# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Stretch < Data.define(:lines, :from, :to)
      def span(text)
        start = lines.spot(from)
        Span.new(place: start.place, before: start.before, text:, after: lines.spot(to).after)
      end
    end
  end
end
