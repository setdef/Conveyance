# frozen_string_literal: true

module Conveyance
  class Doxygen
    class LoneMacro < Data.define(:text)
      def name = text.chop

      def meaning = text.end_with?("(") ? "#{name}(x)=x" : "#{name}="
    end
  end
end
