# frozen_string_literal: true

module Conveyance
  class Ruby
    class StayingLines
      def initialize(parts, above)
        @parts = parts
        @comment = parts.text
        @above = above
      end

      def to_a
        staying = [*@parts.code_directives, *@parts.hidden, *tools]
        return framed(staying.join).lines(chomp: true) if staying.any?

        @above.exposed? ? [mark] : []
      end

      private def framed(staying) = [opening, staying, @comment[/^=end.*/]].join

      private def opening = @comment[/\A=begin.*\n/]

      private def tools
        found = @parts.tools
        ["#{opening ? '--' : mark}\n", *found] if found.any?
      end

      # RDoc doesn't print what is below it. To RDoc it is an empty comment.
      private def mark = "#{@comment[/\s*/]}#--"
    end
  end
end
