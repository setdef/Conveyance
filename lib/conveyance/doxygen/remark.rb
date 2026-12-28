# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Remark < Data.define(:gap, :apart)
      def text = gap.text

      def code = gap.code

      def to_s = " #{gap}"
    end
  end
end
