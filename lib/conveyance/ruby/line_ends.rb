# frozen_string_literal: true

module Conveyance
  class Ruby
    module LineEnds
      SPACE = "\v"

      JOINT = "\0"

      SPACED = ::RDoc::Text::SPACE_SEPARATED_LETTER_CLASS

      # RDoc prints a space for each of these in its own markup, and none in
      # Markdown.
      LOST = /(?<!#{SPACED})#{SPACE}|#{SPACE}(?!#{SPACED})/

      private_constant :SPACED, :LOST

      def self.join(parts)
        # TomDoc's parser puts a part that is only a space between two lines.
        parts.join(JOINT).gsub(/#{JOINT}? #{JOINT}/, SPACE)
      end

      def self.split(text) = text.gsub(LOST, "&#32;#{SPACE}").split(/(?=[#{SPACE}#{JOINT}\n])/)
    end
  end
end
