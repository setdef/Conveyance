# frozen_string_literal: true

module Conveyance
  class Ruby
    class Markdown < ::RDoc::Markup::ToMarkdown
      # With the four spaces and "# " in front of a method in a class, 80.
      WIDTH = 74

      private_constant :WIDTH

      def self.from(document) = document.accept(new).strip

      def initialize
        super
        self.width = WIDTH
      end

      def accept_block_quote(quote) = set_apart { super }

      def accept_heading(heading) = set_apart { super }

      def accept_list_start(list) = set_apart { super }

      def accept_paragraph(paragraph) = set_apart { super }

      def accept_rule(rule) = set_apart { super }

      def accept_verbatim(verbatim) = set_apart { super }

      def convert_string(text) = Prose.new(text:).to_s

      def handle_PLAIN_TEXT(text) = emit_inline(convert_string(text))

      def handle_TT(text) = emit_inline(Code.new(text:).to_s)

      def add_tag(_tag, mark, content) = emit_inline("#{mark}#{content}#{mark}")

      def handle_tag(nodes, mark, _tag)
        emit_inline(mark)
        traverse_inline_nodes(nodes)
        emit_inline(mark)
      end

      def handle_regexp_RDOCLINK(link) = link

      # RDoc links a name in Markdown unless two backslashes are before it.
      def handle_regexp_SUPPRESSED_CROSSREF(name) = "\\\\#{convert_string(name.delete_prefix('\\'))}"

      def wrap(text)
        Paragraph.new(text:, width: width - indent).lines.each do |line|
          use_prefix or @res << (" " * indent)
          @res << line << "\n"
        end
      end

      private def set_apart
        @res << "\n" unless @prefix || @res.last(2).join.end_with?("\n\n")
        yield
      end
    end
  end
end
