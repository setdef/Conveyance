# frozen_string_literal: true

module Conveyance
  class Ruby
    class BlockParser < Data.define(:format)
      PARSERS = ::RDoc::Text::MARKUP_FORMAT.merge("rdoc" => MarkupParser, "rd" => RdParser).freeze

      private_constant :PARSERS

      def parse(text, numbers = 0..)
        marked = MarkedText.new(text:, format:).mark(numbers)
        document = PARSERS[format].parse(marked)
        readable = Container.all_in(document.parts).flat_map(&:marks)
        (readable.size == BlockMark.all_in(marked).size) ? document : parse(text, readable.map(&:number))
      end
    end
  end
end
