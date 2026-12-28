# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Lookalike < Data.define(:ours, :theirs)
      # A name in capitals, or between underscores, with parentheses or with a type and a name
      # behind it. A type in capitals has only a name there.
      MACRO = /\b(?:_*[A-Z][A-Z\d_]*|_[A-Z]\w*_)(?:\(| (?=\w+(?: \w+)*[ *&]+\w))/

      private_constant :MACRO

      def macro
        found = ours.gsub(MACRO).to_a
        others = theirs.gsub(MACRO).to_a
        [*(found - others), *(others - found)].first&.then { |text| LoneMacro.new(text:) }
      end
    end
  end
end
