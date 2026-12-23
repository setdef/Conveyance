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
        staying = @parts.hidden + tools
        return framed(staying.join).lines(chomp: true) if staying.any?

        @above.exposed? ? [mark] : []
      end

      # RDoc follows some directives only in a comment that starts with ##.
      private def framed(staying) = [@comment[/\A(?:\s*##|=begin.*)\n/], staying, @comment[/^=end.*/]].join

      private def tools
        found = @parts.tools
        found.empty? ? found : ["#{mark}\n", *found]
      end

      # RDoc doesn't print what is below it. To RDoc it is an empty comment.
      private def mark = "#{@comment[/\s*/]}#--"
    end
  end
end
