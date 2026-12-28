# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Spot < Data.define(:place, :line, :column)
      def before = line.byteslice(0, column).to_s

      def after = line.byteslice(column..).to_s.chomp
    end
  end
end
