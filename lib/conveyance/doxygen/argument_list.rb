# frozen_string_literal: true

module Conveyance
  class Doxygen
    class ArgumentList < Data.define(:text)
      INSIDE = /\((?<inside>(?:[^()]|\(\g<inside>\))*)\)/

      # Doxygen 1.9.1 doesn't expand a macro that has a name and `...` for its parameters, so each
      # has a name.
      NAMES = [*"x".."z", *"a".."w"].freeze

      private_constant :INSIDE, :NAMES

      def parameters = NAMES.first(separators + 1)

      # A comma in the parentheses of an argument doesn't start another one.
      private def separators = text[INSIDE, "inside"].to_s.gsub(INSIDE, "").count(",")
    end
  end
end
