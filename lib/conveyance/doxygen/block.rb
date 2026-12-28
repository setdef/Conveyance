# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Block < Data.define(:piece, :heading, :header)
      TYPE = /\b(?:class|struct|union)\b.*?(\w+)(?: final)?(?::(?!:).*)?\{/

      # The body of a function, or a value.
      INSIDE = /=|->|\)(?: ?(?:const|volatile|noexcept|override|final|try)\b|&)*\{/

      # A word alone is a macro, which can stand for a namespace.
      OPEN = /\A\w+\{|\b(?:namespace|extern)\b/

      private_constant :TYPE, :INSIDE, :OPEN

      def type = heading[TYPE, 1]

      def own? = heading.match?(INSIDE) || !heading.match?(header ? /#{OPEN}|\b(?:class|struct|union|enum)\b/ : OPEN)
    end
  end
end
