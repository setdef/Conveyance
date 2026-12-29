# frozen_string_literal: true

module Conveyance
  class JavaScript
    class ByHand < Address
      def explained = [name]
    end
  end
end
