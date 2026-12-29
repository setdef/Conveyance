# frozen_string_literal: true

module Conveyance
  class Doxygen
    module Steps
      ROOT = "."

      def self.of(path) = [*Pathname(path).ascend.map(&:to_s), ROOT]
    end
  end
end
