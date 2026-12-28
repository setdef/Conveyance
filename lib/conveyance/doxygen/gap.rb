# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Gap < Part
      def code = text.b.gsub(/[^\n]/n, " ")

      def to_s = lines

      def sign = nil
    end
  end
end
