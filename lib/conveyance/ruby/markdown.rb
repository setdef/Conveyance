# frozen_string_literal: true

module Conveyance
  class Ruby
    class Markdown < ::RDoc::Markup::ToMarkdown
      # With the four spaces and "# " in front of a method in a class, 80.
      WIDTH = 74

      private_constant :WIDTH

      def self.from(document) = SpacedDocument.new(document:).to_document.accept(new).rstrip

      def initialize
        super
        self.width = 10_000
      end

      def end_accepting
        # RDoc wraps a paragraph but writes a heading, a label, and a table's
        # cell as they are, so code gets its spaces back after all of them.
        super.tr(Paragraph::UNBROKEN, " ")
      end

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

      def handle_regexp_SUPPRESSED_CROSSREF(name)
        # RDoc links a name in Markdown unless two backslashes are before it.
        "\\\\#{convert_string(name.delete_prefix('\\'))}"
      end

      def wrap(text)
        # RDoc writes each line as it is, since none reaches its width.
        Paragraph.new(text:, width: WIDTH - indent).lines.each { |line| super(line) }
      end
    end
  end
end
