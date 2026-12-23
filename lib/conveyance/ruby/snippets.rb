# frozen_string_literal: true

module Conveyance
  class Ruby
    class Snippets
      # The mark that starts a snippet, with the notice below it. A notice goes on
      # in the lines below that are indented more.
      START = /^(?<margin>[ \t]*\#[ \t]*)SPDX-SnippetBegin.*\n
        (?:(?:[ \t]*\#[ \t]*\n)* \k<margin>SPDX-[\w-]+:.*\n (?:\k<margin>[ \t]+\S.*\n)*)*/x

      STOP = /#[ \t]*SPDX-SnippetEnd/

      private_constant :START, :STOP

      attr_reader :by_line

      def initialize(text)
        @open = []
        @by_line = text.gsub(/#{START}|.*\n|.+/).flat_map { |piece| [after(piece)] * piece.lines.size }
      end

      private def after(piece)
        @open.push(Snippet.new(notice: piece.gsub(/^[ \t]*# ?/, "").squeeze("\n"))) if piece.match?(START)
        @open.pop if piece.match?(STOP)
        @open.last || Snippet::NONE
      end
    end
  end
end
