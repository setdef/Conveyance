# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Traits < Data.define(:words, :apart, :snippet, :says, :checks, :links, :lone)
      def self.from(facts)
        facts => { text:, apart:, snippet:, says:, checked:, unsure:, links:, lone: }
        new(words: Words.in(text), apart:, snippet:, says:, checks: [*checked].map { |cause| Check.new(cause:) } + [*unsure].map { |settings| PossibleCheck.new(settings:) }, links:, lone:)
      end

      def documentation? = words.documentation? && !(apart && words.notice?)

      def objections(scope) = checks.map(&:objection) + Objections.new(traits: self).to_a + scope.objections(links) + unused

      private def unused = lone.map { |name| ["links to #{name}, which nothing else in this file uses, so TypeScript's check would report #{name} as unused after the move. Move the comment by hand, and take #{name} out of this file"] }
    end
  end
end
