# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Statement < Data.define(:code, :above, :behind, :type)
      def free? = type.nil?

      def match?(pattern) = code.match?(pattern)

      def place = above.site.place

      def file = place.file

      def callee = code.text[/\w+(?=\()/]

      def covers?(line) = line.between?(place.line, last_line)

      def last_line = behind.ending.place.line

      def room(lines) = CommentStyle.of(lines.fetch(0)).behind? ? behind : above
    end
  end
end
