# frozen_string_literal: true

module Conveyance
  class JavaScript
    class SourceComment < Data.define(:span, :traits)
      def self.from(file, facts)
        facts => { line:, before:, text:, after: }
        new(span: Span.new(place: Place.new(file:, line:), before:, text:, after:), traits: Traits.from(facts))
      end

      def to_s = traits.words.to_s

      def on(names, explained:) = span.comment(names:, explained:, text: to_s, homes: [names.fetch(0).file])

      def problem(name, parts) = Problem.about(name, span.place, parts)
    end
  end
end
