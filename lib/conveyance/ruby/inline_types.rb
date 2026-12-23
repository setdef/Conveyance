# frozen_string_literal: true

module Conveyance
  class Ruby
    class InlineTypes < Data.define(:comment)
      # RBS doesn't name the comments it parses.
      NOWHERE = Pathname(File::NULL)

      private_constant :NOWHERE

      def same?(other) = to_a == other.to_a

      def to_a = blocks.flat_map { |block| block.each_paragraph([]).filter_map { |paragraph| source(paragraph) } }

      private def blocks = ::RBS::AST::Ruby::CommentBlock.build(::RBS::Buffer.new(name: NOWHERE, content: comment), ::Prism.parse_comments(comment))

      private def source(paragraph)
        # A paragraph that isn't an annotation is a location alone.
        paragraph.is_a?(::RBS::Location) ? nil : paragraph.location.source
      end
    end
  end
end
