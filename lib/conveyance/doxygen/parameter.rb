# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Parameter < Data.define(:forms)
      # A last word, which can be the name of a parameter or part of its type, and the bounds
      # of an array.
      NAME = /(?<=[\w>*&]) ?(?<!\w)\w+(?=(?:\[\w*\])*\z)/

      private_constant :NAME

      def self.of(code)
        # The value that it gets by itself, and the name of a callback, tell nothing apart.
        type = code.sub(/=.*/, "").sub(/\(\*\w+\)/, "(*)")
        new(forms: [type, type.sub(NAME, "")])
      end

      def alike?(other) = forms.intersect?(other.forms)
    end
  end
end
