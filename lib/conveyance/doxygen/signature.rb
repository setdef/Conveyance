# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Signature < Data.define(:name, :types, :qualifiers)
    end
  end
end
