# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Traits < Data.define(:words, :apart, :snippet, :says, :links, :stake)
      def self.from(facts)
        facts => { text:, apart:, snippet:, says:, links: }
        new(words: Words.in(text), apart:, snippet:, says:, links:, stake: Stake.from(facts))
      end

      def documentation? = words.documentation? && !(apart && words.notice?)

      def objections(scope) = stake.objections + SlashComment.new(words:, snippet:).objections + scope.objections(links)
    end
  end
end
