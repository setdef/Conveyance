# frozen_string_literal: true

module Conveyance
  class Ruby
    class ReadableText < Data.define(:text)
      def to_s
        top = text[Directives::TOP].to_s
        empty(empty(top, Directives::MAGIC) + text.delete_prefix(top), Directives::TOOL)
      end

      private def empty(lines, pattern) = lines.gsub(pattern) { |found| "#\n" * found.count("\n") }
    end
  end
end
