# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayComment < Data.define(:code)
      def destination
        call = code.call
        return Nowhere.below_call(call) if call

        # Doxygen documents nothing with a comment on a member of a class that it hasn't seen.
        member = code.member
        return Destination.new(name: member, statements: []) if member

        Nowhere.unknown(code.start) if code.declares?
      end
    end
  end
end
