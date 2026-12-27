# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Statement
      attr_reader :code, :place, :file

      def initialize(site, code, ending)
        @site = site
        @code = code
        @ending = ending
        @place = site.place
        @file = @place.file
        @line = @place.line
      end

      def distance(comment) = (@line - comment.last_line).abs

      def covers?(line) = line.between?(@line, @ending.place.line)

      def addition(lines) = (CommentStyle.of(lines.fetch(0)).behind? ? @ending : @site).addition(lines)

      def objections(comment) = Fault.new(@site, @ending, behind: comment.style.behind?).to_a
    end
  end
end
