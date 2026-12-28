# frozen_string_literal: true

module Conveyance
  class Doxygen
    class TightCode < Data.define(:text)
      SPACE = /(?<=\W) | (?=\W)/

      private_constant :SPACE

      def self.none = new(text: "")

      def self.of(code) = new(text: code.split.join(" ").gsub(SPACE, ""))

      def match?(pattern) = text.match?(pattern)
    end
  end
end
