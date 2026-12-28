# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayComment < Data.define(:code)
      def destination(home)
        call = code.call
        return Nowhere.below_call(call) if call

        # Doxygen documents nothing with a comment on a member of a class that it hasn't seen.
        member = code.member
        return home.without(member) if member

        Nowhere.unknown(code.start) if code.declares?
      end
    end
  end
end
