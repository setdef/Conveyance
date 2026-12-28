# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayComment < Data.define(:code)
      def destination
        # Doxygen documents nothing with a comment on a member of a class that it hasn't seen.
        member = code.member
        return Destination.new(name: Name.new(word: member), statements: []) if member

        Nowhere.unknown(Name.new(word: code.start)) if code.declares?
      end
    end
  end
end
