# frozen_string_literal: true

module Conveyance
  class Ruby
    class Container < Data.define(:parts)
      LISTS = %i[BULLET NUMBER LALPHA UALPHA].freeze

      private_constant :LISTS

      def self.all_in(parts)
        lists = parts.grep(::RDoc::Markup::List) #: Array[::RDoc::Markup::List]
        [new(parts:), *lists.select { |list| LISTS.include?(list.type) }.flat_map(&:items).flat_map { |item| all_in(item.parts) }]
      end

      def marks
        paragraphs = parts.grep(::RDoc::Markup::Paragraph) #: Array[::RDoc::Markup::Paragraph]
        paragraphs.flat_map { |paragraph| BlockMark.all_in(paragraph.text) }
      end

      def fill
        parts.replace(parts.flat_map { |part| part.is_a?(::RDoc::Markup::Paragraph) ? BlockMark.pieces(part.text).flat_map(&:parts) : [part] })
      end
    end
  end
end
