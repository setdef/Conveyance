# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Joining
      def initialize(members)
        @members = members
        @defined = members.select(&:definition?).to_h { |member| [member.body, member.signature] }
      end

      def things = joined.group_by { |signature, _records| signature.name }.flat_map { |name, alike| Overloads.new(name:, alike: alike.map(&:last)).things }

      private def joined = @members.group_by { |member| @defined.fetch(member.body, member.signature) }.sort_by { |_signature, records| records.filter_map(&:place).min }
    end
  end
end
