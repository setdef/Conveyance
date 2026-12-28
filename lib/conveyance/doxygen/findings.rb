# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Findings
      def initialize(findings, things)
        @findings = findings
        @declarations = Declarations.new(findings.map(&:destination), things)
      end

      def reading = Reading.new(comments: comments(@findings), declarations: @declarations.to_a, problems: @findings.flat_map { |finding| finding.problems(@declarations) }, explained: comments(@findings.select(&:lost?)))

      private def comments(findings) = findings.select(&:counted?).map(&:to_comment)
    end
  end
end
