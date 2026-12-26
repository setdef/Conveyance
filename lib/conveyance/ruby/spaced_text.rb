# frozen_string_literal: true

module Conveyance
  class Ruby
    class SpacedText
      # Stands between an item and a list in it until the outermost list ends.
      NEST = "\f"

      private_constant :NEST

      def initialize
        @parts = []
      end

      def <<(part)
        part = part.delete_prefix("\n") if blank?
        @parts << part unless part.empty?
        self
      end

      def join = @parts.join

      def apart = self << "\n"

      def nest
        @parts << NEST unless blank?
      end

      def start_list
        apart
        @start = @parts.size
      end

      def end_list
        list = @parts.slice!(@start..).to_a.join
        # Where another blank line is in the list, RDoc prints a list right below its
        # item twice.
        @parts << list.gsub(NEST, list.rstrip.include?("\n\n") ? "\n" : "")
      end

      private def blank? = @parts.empty? || @parts.last(2).join.end_with?("\n\n")
    end
  end
end
