# frozen_string_literal: true

module Conveyance
  class Ruby
    class ReadableText < Data.define(:text)
      LEFT_OUT = /#{Directives::TOOL}|#{Directives::INCLUDE}/

      private_constant :LEFT_OUT

      def to_s
        # RDoc takes the markup of a file from its first comment, which is the one
        # below the magic comments it drops. It has to find them as they are.
        ::RDoc::Encoding.remove_magic_comment(text).gsub(LEFT_OUT) { |found| "#\n" * found.count("\n") }
      end
    end
  end
end
