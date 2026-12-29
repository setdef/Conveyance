# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayComment < Data.define(:comment)
      def destination(found)
        found.code.undocumented(found.headers) unless comment.surroundings.hidden? || comment.subject
      end
    end
  end
end
