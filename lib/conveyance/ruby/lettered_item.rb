# frozen_string_literal: true

module Conveyance
  class Ruby
    class LetteredItem < Data.define(:item)
      def to_a
        first, *others = parts = item.parts
        first.is_a?(::RDoc::Markup::Paragraph) ? [led(*first.parts), *others] : [::RDoc::Markup::Paragraph.new(letter.rstrip), *parts]
      end

      private def led(text, *lines) = ::RDoc::Markup::Paragraph.new(letter + text, *lines)

      private def letter = item.label.to_s
    end
  end
end
