# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NextCode < Data.define(:text, :started)
      # An assertion, a block such as `extern "C" {`, another name for a namespace, and the import
      # of a module. In the grammar of the language, none of them declares a name.
      NAMELESS = /\A\s*(?:(?:static_assert|_Static_assert)\b|extern\s*"|namespace\b[^{]*=|(?:export\s+)?import\s)/

      # An empty declaration, or the end of a block. Behind other code, it ends a declaration.
      ENDS = %w[; }].freeze

      private_constant :NAMELESS, :ENDS

      def nameless? = text.match?(NAMELESS) || (ENDS.include?(text) && !started)
    end
  end
end
