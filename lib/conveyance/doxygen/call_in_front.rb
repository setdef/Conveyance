# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CallInFront
      def initialize(copy)
        @copy = copy
        @goes_on = false
      end

      def pass(draft)
        @goes_on = draft.open_call.goes_on?
      end

      def end_above(code, draft)
        ends = draft.open_call.ends_above?(code)
        @copy.end_call if ends || @goes_on
        @goes_on = false
        ends
      end
    end
  end
end
