# frozen_string_literal: true

module Conveyance
  class Ruby
    class ReadableText < Data.define(:text)
      def to_s
        top = without_files[Directives::TOP].to_s
        empty(empty(top, Directives::MAGIC) + without_files.delete_prefix(top), Directives::TOOL)
      end

      # RDoc takes a directive with a backslash before it for text.
      private def without_files = text.gsub(HiddenLines::INCLUDE) { |mark| "#{mark}\\" }

      private def empty(lines, pattern) = lines.gsub(pattern) { |found| "#\n" * found.count("\n") }
    end
  end
end
