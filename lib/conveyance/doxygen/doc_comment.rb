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

      def about_code?(vocabulary) = words.about_code?(vocabulary, alone: @circumstances.apart)

      def documents?(vocabulary) = about_code?(vocabulary) && !@circumstances.own

      def read_as(vocabulary)
        section = words.section
        return "/** \\#{section} */" if section

        @mark.in_place_of(@style) if documents?(vocabulary)
      end
    end
  end
end
