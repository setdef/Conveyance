# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Name < Data.define(:scope, :word, :file, :rank)
      def initialize(word:, scope: "", file: nil, rank: 0) = super

      def to_s = "#{scope}#{word}"
    end
  end
end
