# frozen_string_literal: true

module Conveyance
  class Ruby
    class Paragraph < Data.define(:text)
      def parts = [::RDoc::Markup::Paragraph.new(text)]

      def to_markdown(mark:, margin:)
        first, *others = LineEnds.split(text)
        hang = " " * mark[/.*\z/].to_s.size
        # A space in front of a letter below a joint would show, unless RDoc takes it for
        # the item's margin.
        others.map! { |line| (line.start_with?(LineEnds::JOINT) ? margin : hang) + ParagraphLine.new(text: line[1..].to_s).later }
        [mark + ParagraphLine.new(text: first.to_s).first, *others, ""].join("\n")
      end
    end
  end
end
