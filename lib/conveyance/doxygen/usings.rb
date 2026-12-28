# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Usings < Data.define(:written)
      def without(members) = members.reject { |member| member.marks.any? && over?(member) }

      private def over?(member) = written.at([member.place].compact, member.word).any?(&:using?)
    end
  end
end
