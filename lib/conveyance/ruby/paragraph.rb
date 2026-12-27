# frozen_string_literal: true

module Conveyance
  class Ruby
    class Paragraph < Data.define(:text)
      def parts = [::RDoc::Markup::Paragraph.new(text)]

      def to_markdown(indent)
        first, *others = LineEnds.split(text)
        [indent.mark + ParagraphLine.new(text: first.to_s).first, *others.map { |line| ParagraphLine.below(line, indent) }, ""].join("\n")
      end
    end
  end
end
