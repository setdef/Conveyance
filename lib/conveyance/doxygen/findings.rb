# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Findings
      def initialize(findings, things)
        @findings = findings
        @declarations = Declarations.new(findings.map(&:destination), things)
      end

      def reading = Reading.new(comments: @findings.map(&:to_comment), declarations: @declarations.to_a, problems: @findings.flat_map { |finding| finding.problems(@declarations) }, explained: @findings.flat_map(&:explained))
    end
  end
end
