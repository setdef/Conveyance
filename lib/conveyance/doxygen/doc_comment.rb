# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DocComment
      attr_reader :span, :mark, :circumstances, :place, :last_line, :style

      def initialize(span, mark, circumstances)
        text = span.text
        @span = span
        @mark = mark
        @circumstances = circumstances
        @place = span.place
        @last_line = @place.line + text.count("\n")
        @style = CommentStyle.of(text)
      end

      def words = @words ||= Words.in(@span.text)

      def with(line, circumstances) = self.class.new(line.added_to(@span), @mark, circumstances)

      def documents?(vocabulary) = words.about_code?(vocabulary, alone: @circumstances.apart)

      def read_as(vocabulary)
        section = words.section
        return "/** \\#{section} */" if section

        documents?(vocabulary) ? @mark.in_place_of(@style) : ""
      end
    end
  end
end
