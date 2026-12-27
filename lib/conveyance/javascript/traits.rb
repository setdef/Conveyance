# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Traits < Data.define(:words, :apart, :snippet, :says, :checks, :links)
      def self.from(facts)
        facts => { text:, apart:, snippet:, says:, checked:, links: }
        new(words: Words.in(text), apart:, snippet:, says:, checks: [*checked].map { |cause| Check.new(cause:) }, links:)
      end

      def documentation? = words.documentation? && !(apart && words.notice?)

      def objections(scope) = checks.map(&:objection) + Objections.new(traits: self).to_a + scope.objections(links)
    end
  end
end
