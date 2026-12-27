# frozen_string_literal: true

module Conveyance
  class Ruby
    class Table < Data.define(:source)
      class Parser < ::RDoc::Markdown
        def parse_table_cells(table) = table
      end

      # RDoc finds the cells of a row the same way.
      CELL = /(?:\\.|[^|\n])+/

      private_constant :Parser, :CELL

      def parts = Parser.parse(source).parts

      def to_markdown(indent) = "\n#{indent.block(source.gsub(CELL) { |cell| convert(cell) })}\n\n"

      private def convert(cell) = InlineMarkdown.new.attributes(cell.gsub("\\|", "|")).gsub("|", "\\|")
    end
  end
end
