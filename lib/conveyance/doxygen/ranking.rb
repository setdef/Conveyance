# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Ranking
      def initialize(members)
        @signatures = members.sort_by { |_signature, alike| alike.filter_map(&:place).min }.map(&:first)
      end

      def names
        # A name for each signature. No comment that moves changes the order of the code.
        @signatures.group_by(&:name).values.flat_map { |alike| alike.each_with_index.map { |signature, rank| [signature, signature.name.with(rank:)] } }.to_h
      end
    end
  end
end
