# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Pair
      attr_reader :declarations, :subjects, :findings

      def initialize(answers)
        homes, implementations = answers.partition(&:home?)
        declared = homes.fetch(0)
        @scope = declared.scope
        @declarations = declared.subjects.map(&:declaration)
        home = Home.new(declarations)
        # Every file can use what a script declares, but a script beside the
        # declarations of a module declares it for itself.
        exporting = declared.module? ? implementations.select(&:module?) : implementations
        @subjects = exporting.flat_map(&:leads).filter_map { |lead| lead.follow(home, @scope) }
        @findings = @subjects.flat_map { |subject| subject.findings(home) }
      end

      def comments
        # A comment can be on two things, as in `exports.pay = exports.give = () => {}`.
        findings.group_by(&:span).values.filter_map { |same| same.inject(:+).to_comment }
      end

      def problems = findings.flat_map { |finding| finding.problems(@scope) }
    end
  end
end
