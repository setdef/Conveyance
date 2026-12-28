# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayComment < Data.define(:comment)
      def destination(_comment, code, headers)
        code.undocumented(headers) unless comment.surroundings.hidden? || comment.subject
      end
    end
  end
end
