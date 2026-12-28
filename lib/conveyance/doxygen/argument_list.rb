# frozen_string_literal: true

module Conveyance
  class Doxygen
    class ArgumentList < Data.define(:text)
      INSIDE = /\((?<inside>(?:[^()]|\(\g<inside>\))*)\)/

      # A comma in the parentheses of an argument doesn't start another one.
      NO_SEPARATOR = /#{INSIDE}|[^,]/

      private_constant :INSIDE, :NO_SEPARATOR

      def parameters
        # Doxygen 1.9.1 doesn't expand a macro that has a name and `...` for its parameters, so
        # each has a name.
        "x".upto("zz").first(separators + 1)
      end

      private def separators = text[INSIDE, "inside"].to_s.gsub(NO_SEPARATOR, "").size
    end
  end
end
