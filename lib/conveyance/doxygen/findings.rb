# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Findings
      def initialize(findings, documentation)
        placed, lost = findings.partition(&:placed?)
        @findings = findings
        @lost = lost
        @declarations = DeclarationList.new(placed.map(&:aim), documentation)
      end

      def reading = Reading.new(comments: comments(@findings), declarations: @declarations.to_a, problems:, explained: comments(@lost))

      private def problems = @findings.flat_map { |finding| finding.problems(@declarations) }

      private def comments(findings) = findings.select { |finding| finding.aim.counted? }.map(&:to_comment)
    end
  end
end
