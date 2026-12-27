# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Stake < Data.define(:checks, :lone)
      def self.from(facts)
        facts => { checked:, unsure:, lone: }
        new(checks: [*checked].map { |cause| Check.new(cause:) } + [*unsure].map { |settings| PossibleCheck.new(settings:) }, lone:)
      end

      def objections = checks.map(&:objection) + unused

      private def unused = lone.map { |name| ["links to #{name}, which nothing else in this file uses, so TypeScript's check would report #{name} as unused after the move. Move the comment by hand, and take #{name} out of this file"] }
    end
  end
end
