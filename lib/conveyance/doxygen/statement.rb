# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Statement < Data.define(:code, :site, :ending, :type)
      def free? = type.nil?

      def match?(pattern) = code.match?(pattern)

      def place = site.place

      def file = place.file

      def callee = code.text[/\w+(?=\()/]

      def covers?(line) = line.between?(place.line, last_line)

      def last_line = ending.place.line

      def room(lines)
        above = Above.new(site:)
        CommentStyle.of(lines.fetch(0)).behind? ? Behind.new(above:, ending:) : above
      end
    end
  end
end
