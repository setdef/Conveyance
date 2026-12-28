# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Surroundings < Data.define(:nesting, :sections, :unread)
      def shared? = !nesting.own? && !(unread && inside?)

      def inside? = nesting.inside?

      def snippet? = sections.snippet

      def hidden? = sections.hidden
    end
  end
end
