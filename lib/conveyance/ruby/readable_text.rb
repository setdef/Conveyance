# frozen_string_literal: true

module Conveyance
  class Ruby
    class ReadableText < Data.define(:text)
      LEFT_OUT = /#{Directives::TOOL}|#{Directives::INCLUDE}/

      private_constant :LEFT_OUT

      def to_s = text.gsub(LEFT_OUT) { |found| "#\n" * found.count("\n") }
    end
  end
end
