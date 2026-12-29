# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Statement < Data.define(:code, :type, :site, :ending)
      # What takes over names, and doesn't define another name for a type.
      USING = /\Ausing (?!\w+=)/

      private_constant :USING

      def match?(pattern) = code.match?(pattern)

      def free? = type.nil?

      def using? = match?(USING)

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
