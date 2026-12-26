# frozen_string_literal: true

module Conveyance
  class Ruby
    class ReadableText < Data.define(:text)
      def to_s
        top = text[Directives::TOP].to_s
        # RDoc takes a directive with a backslash before it for text.
        empty(empty(top, Directives::MAGIC) + text.delete_prefix(top), Directives::TOOL).gsub(HiddenLines::INCLUDE) { |mark| "#{mark}\\" }
      end

      private def empty(lines, pattern) = lines.gsub(pattern) { |found| "#\n" * found.count("\n") }
    end
  end
end
