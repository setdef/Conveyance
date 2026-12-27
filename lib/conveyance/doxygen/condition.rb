# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Condition
      # A directive and what it asks, up to a comment.
      ASKED = %r{\A\s*\#\s*(?:el)?if\s+(\w+)\s*(?:\z|//|/\*)}

      private_constant :ASKED

      def initialize(directive)
        @answer = directive[ASKED, 1].to_s.downcase
      end

      def never? = %w[0 false].include?(@answer)

      def always? = %w[1 true].include?(@answer)
    end
  end
end
