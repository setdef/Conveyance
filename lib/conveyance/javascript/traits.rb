# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Traits < Data.define(:words, :apart, :snippet, :says, :checked, :links)
      def self.from(facts)
        facts => { text:, apart:, snippet:, says:, checked:, links: }
        new(words: Words.in(text), apart:, snippet:, says:, checked:, links:)
      end

      def documentation? = words.documentation? && !(apart && words.notice?)

      def objections(scope) = Objections.new(traits: self).to_a + scope.objections(links)
    end
  end
end
