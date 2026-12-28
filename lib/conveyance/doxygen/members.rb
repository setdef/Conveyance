# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Members < Data.define(:found)
      def marks = Marks.new(found)

      def things = found.map(&:to_thing)

      def text_at(place) = found.flat_map(&:members).find { |member| member.place == place }&.text.to_s
    end
  end
end
