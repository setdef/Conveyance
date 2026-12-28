# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Choice
      def initialize(condition, inside:)
        @off = condition.never?
        @settled = condition.always?
        @first = inside
        @other = false
      end

      def off? = @off

      def left_out? = @off || @other

      def one? = @settled || @other

      def turn(condition, partial:)
        @first ||= !@off && partial
        @off = @settled || condition.never?
        @other = @first
      end
    end
  end
end
