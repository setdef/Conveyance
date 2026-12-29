# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Way
      def initialize(file, start)
        steps = Steps.of(file)
        @length = steps.index(start)
        @steps = steps.first(@length.to_i)
      end

      def none? = !@length

      def listed? = @length == 0

      def direct? = @length == 1

      def free?(exclusion) = @steps.none? { |step| exclusion.fit?(step) }
    end
  end
end
