# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Joins
      def initialize(members)
        @members = members
        @defined = members.select(&:definition?).to_h { |member| [member.body, member.signature] }
      end

      def signature(member) = @defined.fetch(member.body, member.signature)

      def groups = @members.group_by { |member| signature(member) }
    end
  end
end
