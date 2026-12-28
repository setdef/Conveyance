# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Name < Data.define(:scope, :word, :file, :rank)
      def to_s = "#{scope}#{word}"
    end
  end
end
