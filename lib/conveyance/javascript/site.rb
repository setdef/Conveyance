# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Site < Data.define(:place, :before)
      def addition(lines) = Edit.new(place:, count: 0, lines: lines.map { |line| line.empty? ? line : before + line })

      def behind_code? = before.match?(/\S/)
    end
  end
end
