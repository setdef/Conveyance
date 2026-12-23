# frozen_string_literal: true

module Conveyance
  class Ruby
    class Paragraph < Data.define(:text, :mark, :margin)
      def to_s
        first, *others = LineEnds.split(text)
        others.map! { |line| indentation(line) + ParagraphLine.new(text: line[1..].to_s).later }
        [mark + ParagraphLine.new(text: first.to_s).first, *others, ""].join("\n")
      end

      # A space in front of a letter below a joint would show, unless RDoc takes it for
      # the item's margin.
      private def indentation(line) = line.start_with?(LineEnds::JOINT) ? margin : " " * mark[/.*\z/].to_s.size
    end
  end
end
