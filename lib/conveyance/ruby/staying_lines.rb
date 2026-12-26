# frozen_string_literal: true

module Conveyance
  class Ruby
    class StayingLines
      # RDoc follows some directives only in a comment that starts with ##.
      FOLLOWED = /:[\w-]+:/

      private_constant :FOLLOWED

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

      private def framed(staying) = [@comment[staying.match?(FOLLOWED) ? /\A(?:\s*##|=begin.*)\n/ : /\A=begin.*\n/], staying, @comment[/^=end.*/]].join

      private def tools
        found = @parts.tools
        found.empty? ? found : ["#{mark}\n", *found]
      end

      # RDoc doesn't print what is below it. To RDoc it is an empty comment.
      private def mark = "#{@comment[/\s*/]}#--"
    end
  end
end
