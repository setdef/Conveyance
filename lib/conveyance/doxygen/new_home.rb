# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NewHome < Data.define(:header)
      def headers = [header]

      def without(name) = Nowhere.homeless(name, self)

      def to_a = ["in a new header, ", Path.new(file: header), ", or in one that this file includes"]

      def nearest(found) = found
    end
  end
end
