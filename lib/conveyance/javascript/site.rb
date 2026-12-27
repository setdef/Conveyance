# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Site < Data.define(:place, :top, :before)
      def self.from(file, entry)
        entry => { line:, top:, before: }
        new(place: Place.new(file:, line:), top:, before:)
      end

      def addition(lines) = Edit.new(place: place.with(line: top), count: 0, lines: lines.map { |line| line.empty? ? line : before + line })

      def behind_code? = before.match?(/\S/)
    end
  end
end
