# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NextLineComments < Data.define(:lines)
      # A comment that a tool takes for being about the next line.
      PATTERN = %r{\A\s*/[/*].*(?:NOLINTNEXTLINE|cppcheck-suppress|coverity\[)}

      private_constant :PATTERN

      def top(number) = number - lines.first(number - 1).reverse_each.take_while { |line| line.match?(PATTERN) }.size
    end
  end
end
