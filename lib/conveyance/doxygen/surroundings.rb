# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Surroundings
      def initialize
        @snippet = false
        @hidden = false
      end

      def pass(text)
        @snippet = text.include?("SPDX-SnippetBegin") if text.match?(/SPDX-Snippet(?:Begin|End)/)
      end

      def circumstances(text, **)
        section = Words.in(text).section
        @hidden = section.start_with?("cond") if section
        Circumstances.new(snippet: @snippet, hidden: @hidden, **)
      end
    end
  end
end
