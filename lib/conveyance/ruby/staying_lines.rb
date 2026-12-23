# frozen_string_literal: true

module Conveyance
  class Ruby
    class StayingLines
      # What RDoc prints, but is for another tool, or for a lawyer.
      TOOL = /^[ \t]*\#[ \t]*(?:
        (?:rubocop|standard|steep|simplecov|typed|rbs_inline|(?:en)?coding|frozen_string_literal|warn_indent|shareable_constant_value):
        | @rbs\b | Stryker[ ](?:disable|restore)\b | pym[ ]permit\b | noinspection\b | SPDX-[\w-]+:
      ).*\n/x

      INCLUDE = /^[ \t]*#*[ \t]*:include:.*\n/

      # What RDoc follows, or keeps to itself.
      HIDDEN = /
        ^[ \t]*\#*-{2,}\n (?:.*\n)*? (?:[ \t]*\#*\+\+\n | \z)
        | ^(?<lead>[ \t]*\#*[ \t]*):?call-seq:.*\n (?:(?:[ \t]*\#*[ \t]*\n)* \k<lead>[ \t]+\S.*\n)*
        | ^[ \t]*\#*[ \t]*:[\w-]+:(?!:).*\n
        | ^[ \t]*\#:[ \t].*\n
      /x

      private_constant :TOOL, :HIDDEN

      # A Ruby file's text as RDoc has to read it.
      def self.hide(text) = text.gsub(/#{TOOL}|#{INCLUDE}/, "#\n")

      def initialize(lines)
        @lines = lines
      end

      def to_a
        staying = hidden + tools
        return [] if staying.empty?

        [*frame(@lines.first(1)), *staying, *frame(@lines.last(1))].map(&:chomp)
      end

      # RDoc follows some directives only in a comment that starts with ##.
      private def frame(ends) = ends.select { |line| line.strip == "##" || line.start_with?("=begin", "=end") }

      private def hidden = @lines.grep_v(TOOL).join.gsub(HIDDEN).flat_map(&:lines)

      private def tools
        lines = @lines.grep(TOOL)
        lines.empty? ? [] : ["#{lines.join[/\s*/]}#--", *lines]
      end
    end
  end
end
