# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayComment < Data.define(:comment)
      def destination(_comment, code, headers)
        return if comment.surroundings.hidden?

        call = code.call
        return Nowhere.below_call(call) if call

        # Doxygen documents nothing with a comment on a member of a class that it hasn't seen.
        member = code.member
        return headers.home.without(member) if member

        Nowhere.unknown(code.start) if code.declares?
      end
    end
  end
end
