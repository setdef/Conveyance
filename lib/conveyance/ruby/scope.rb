# frozen_string_literal: true

module Conveyance
  class Ruby
    class Scope < Data.define(:name)
      MARKS = { instance: ["#"], singleton: ["."], singleton_instance: [".", "#"] }.freeze

      # RDoc documents the method that a caller calls.
      CALLED = Hash.new { |_called, member| member }.merge("#initialize" => ".new").freeze

      private_constant :MARKS, :CALLED

      def constant(type_name) = (type_name.absolute? || name.empty?) ? type_name.relative!.to_s : "#{name}::#{type_name}"

      def members(kind, member_name) = MARKS.fetch(kind).map { |mark| name + CALLED["#{mark}#{member_name}"] }
    end
  end
end
