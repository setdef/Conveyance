# frozen_string_literal: true

module Conveyance
  class Ruby
    class Paragraph < Data.define(:text, :width)
      # Stands for a space that a line can't break at.
      UNBROKEN = "\0"

      # What stands before the character of a paragraph that would start a
      # heading, a quotation, or a list.
      START = /\A(?:\d+(?=\.\s)|(?=[#>]|[+-]\s))/

      # A space that a line can break at: the next word doesn't start a heading,
      # a quotation, a definition, a list, or a block of code, or make a heading
      # of the line before it. RDoc drops the space of a line break beside some
      # characters outside ASCII.
      BREAK = /(?<=[[:ascii:]]) (?=[[:ascii:]])(?![\s#>:]|[*+=-]+(?:\s|\z)|\d+\.(?:\s|\z)|```)/

      private_constant :START, :BREAK

      def lines
        filled = opened.gsub(BREAK, "\1").gsub(/(.{1,#{width}}|[^\1\n]+)(?:[\1\n]|\z)/, "\\1\n")
        filled.tr("\1#{UNBROKEN}", " ").lines(chomp: true)
      end

      private def opened
        start = text[START] or return text
        text.dup.insert(start.size, "\\")
      end
    end
  end
end
