# frozen_string_literal: true

module Conveyance
  class Ruby
    class Paragraph < Data.define(:text)
      def parts = [::RDoc::Markup::Paragraph.new(text)]

      def to_markdown(mark:, margin:)
        first, *others = LineEnds.split(text)
        hang = " " * mark[/.*\z/].to_s.size
        [mark + ParagraphLine.new(text: first.to_s).first, *others.map { |line| ParagraphLine.below(line, hang:, margin:) }, ""].join("\n")
      end
    end
  end
end
