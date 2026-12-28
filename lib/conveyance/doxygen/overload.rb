# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Overload
      def initialize(thing, written)
        @word = thing.name.word
        @declared = thing.declared
        @written = written
      end

      def declared_like(code)
        # Doxygen takes a function with one type of callback for a function with another, so
        # those with the parameters of the definition come before the ones that it says.
        there = @declared.map { |place| @written.at(place, @word) }
        [there, beside].map { |statements| code.declared_by(statements, @word) }.find(&:any?) || there
      end

      private def beside = @written.like(Pattern.new(@word).name, @declared.map(&:file))
    end
  end
end
