# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Parameters < Data.define(:joined)
      def marks = joined.members.flat_map(&:parameter_marks)

      def destination(_found) = (Nowhere.parameter(joined.name) unless joined.local?)
    end
  end
end
