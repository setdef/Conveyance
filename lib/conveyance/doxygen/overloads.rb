# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Overloads < Data.define(:name, :alike)
      def things
        # No comment that moves changes the order of the code, so each can have a number.
        alike.each_with_index.map { |records, rank| Thing.new(name: name.with(rank:), records:) }
      end
    end
  end
end
