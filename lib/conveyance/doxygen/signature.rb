# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Signature < Data.define(:scope, :word, :file, :types, :qualifiers)
      def common = [scope, word, file]

      def name(rank) = Name.new(scope:, word:, file:, rank:)
    end
  end
end
