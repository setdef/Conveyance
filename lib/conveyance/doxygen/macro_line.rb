# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MacroLine < Data.define(:text)
      # What declares something without the line above it.
      COMPLETE = /\A(?!~?\w+[(;\[=,])[\w~\[]/

      private_constant :COMPLETE

      def part_of?(below, type)
        # Only a macro that stands for a type has a name alone below it, unless that is a
        # constructor's. Attributes and exports are macros too, but a comment below one is on
        # the same declaration, and one above Q_OBJECT looks like it is about that.
        complete = below.match?(COMPLETE)
        return !complete && !below.match?(/\A~?#{type}\(/) if type

        !complete || !text.rstrip.end_with?(")")
      end
    end
  end
end
