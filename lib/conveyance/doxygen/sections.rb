# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Sections < Data.define(:snippet, :hidden)
      SNIPPET = /SPDX-Snippet(Begin|End)/

      private_constant :SNIPPET

      def behind(text)
        tag = text[SNIPPET, 1]
        tag ? with(snippet: tag == "Begin") : self
      end

      def into(command) = with(hidden: command.start_with?("cond"))
    end
  end
end
