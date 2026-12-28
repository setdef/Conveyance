# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Joining
      def initialize(members)
        @members = members
        @defined = members.select(&:definition?).to_h { |member| [member.body, member.signature] }
      end

      def found
        # No comment that moves changes the order of the code, so each can have a number.
        joined.each_with_index.map { |(signature, members), rank| JoinedMembers.new(name: signature.name(rank), members:) }
      end

      private def joined = @members.group_by { |member| @defined.fetch(member.body, member.signature) }
    end
  end
end
