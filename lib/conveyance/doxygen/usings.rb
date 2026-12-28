# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Usings < Data.define(:written)
      def without(members) = members.reject { |member| over?(member) }

      private def over?(member) = written.statement(member.place, member.word).using?
    end
  end
end
