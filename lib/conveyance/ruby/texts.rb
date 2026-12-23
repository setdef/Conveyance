# frozen_string_literal: true

module Conveyance
  class Ruby
    class Texts < Data.define(:implementation, :signatures)
      def to_a = implementation.values + signatures

      def declarations
        declarations = [] #: Array[Declaration]
        FileError.gather(to_a) { |text| text.read_into(declarations) }
        declarations
      end
    end
  end
end
