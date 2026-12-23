# frozen_string_literal: true

module Conveyance
  class Ruby
    class StayingLines
      def initialize(comment, above)
        @comment = comment
        @above = above
      end

      def to_a
        staying = @comment.gsub(Directives::HIDDEN).to_a + tools
        return framed(staying.join).lines(chomp: true) if staying.any?

        @above.exposed? ? [mark] : []
      end

      # RDoc follows some directives only in a comment that starts with ##.
      private def framed(staying) = [@comment[/\A(?:\s*##|=begin.*)\n/], staying, @comment[/^=end.*/]].join

      private def tools
        found = @comment.gsub(Directives::HIDDEN, "").gsub(Directives::TOOL).to_a
        found.empty? ? found : ["#{mark}\n", *found]
      end

      # RDoc doesn't print what is below it. To RDoc it is an empty comment.
      private def mark = "#{@comment[/\s*/]}#--"
    end
  end
end
