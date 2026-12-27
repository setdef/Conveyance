# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Parameters < Data.define(:list)
      def self.of(text) = new(list: text.split(",").map { |code| Parameter.of(code) })

      def alike?(other)
        theirs = other.list
        list.size == theirs.size && list.zip(theirs).all? { |mine, their| their && mine.alike?(their) }
      end
    end
  end
end
