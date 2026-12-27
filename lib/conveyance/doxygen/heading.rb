# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Heading < Data.define(:words)
      TYPES = %w[class struct union enum].freeze

      # What can be between the parameters of a function and its body.
      QUALIFIERS = %w[const volatile noexcept override final & try].freeze

      private_constant :TYPES, :QUALIFIERS

      def behind(word) = tap { words << word }

      def shared?(header)
        return false if words.include?("=") || function?

        # A word alone is a macro, which can stand for a namespace.
        words.one? || words.intersect?(%w[namespace extern]) || (header && words.intersect?(TYPES))
      end

      private def function? = words.include?("->") || (words.reverse_each.find { |word| !QUALIFIERS.include?(word) } == ")")
    end
  end
end
