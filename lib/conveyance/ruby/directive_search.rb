# frozen_string_literal: true

module Conveyance
  class Ruby
    class DirectiveSearch
      attr_reader :found

      def initialize(text)
        @included = []
        @found = find(text.lines).sort_by(&:number)
      end

      def any? = [@found, @included].any?(&:any?)

      # RDoc gives only the last directive of each name, so the others are found once that
      # one has a backslash, which makes it text.
      private def find(lines)
        last = RdocDirective.last_in(lines.join) { |file| @included << file and file }
        return last if last.empty?

        last.each { |directive| directive.escape_in(lines) }
        find(lines) + last
      end
    end
  end
end
