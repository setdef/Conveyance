# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Enclosing
      def initialize
        @open = []
      end

      def type = @open.last

      def pass(sign, code)
        case sign
        when "{" then @open << code.type
        when "}" then @open.pop
        end
      end
    end
  end
end
