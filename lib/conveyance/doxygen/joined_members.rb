# frozen_string_literal: true

module Conveyance
  class Doxygen
    class JoinedMembers < Data.define(:name, :members)
      def to_thing = Thing.new(name:, records: members)

      def destination(found) = MemberComment.new(self, found).destination

      def marks = members.flat_map(&:marks)

      def local? = members.all?(&:local?)

      def declared = members.flat_map(&:declared).uniq

      def member(file) = members.find { |member| member.from?(file) } || members.fetch(0)
    end
  end
end
