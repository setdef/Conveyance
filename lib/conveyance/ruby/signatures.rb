# frozen_string_literal: true

module Conveyance
  class Ruby
    class Signatures < Data.define(:texts)
      def declarations
        declarations = [] #: Array[Declaration]
        FileError.gather(texts) { |text| declarations.concat(text.declarations) }
        declarations
      end
    end
  end
end
