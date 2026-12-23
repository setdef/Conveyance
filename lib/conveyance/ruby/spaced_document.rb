# frozen_string_literal: true

module Conveyance
  class Ruby
    class SpacedDocument < Data.define(:document)
      def to_document = ::RDoc::Markup::Document.new(*spaced(document.parts))

      private def spaced(parts)
        blocks = parts.grep_v(::RDoc::Markup::BlankLine)
        blocks.each_with_object([]) do |block, spaced|
          # RDoc writes a blank line after code.
          spaced << ::RDoc::Markup::BlankLine.new unless spaced.empty? || spaced.last.is_a?(::RDoc::Markup::Verbatim)
          spaced << (block.is_a?(::RDoc::Markup::List) ? spaced_list(block) : block)
        end
      end

      private def spaced_list(list)
        items = list.items.map { |item| ::RDoc::Markup::ListItem.new(item.label, *spaced(item.parts)) }
        ::RDoc::Markup::List.new(list.type, *items)
      end
    end
  end
end
