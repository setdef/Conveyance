# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NameIndex
      def initialize(members)
        @joins = Joins.new(members)
        @names = Ranking.new(@joins.groups).names
        @places = members.select(&:shared?).group_by { |member| name(member) }.transform_values { |alike| alike.flat_map(&:declared).uniq }
      end

      def name(member) = @names.fetch(@joins.signature(member))

      def places(name) = @places.fetch(name, [])
    end
  end
end
