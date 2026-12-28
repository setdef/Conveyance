# frozen_string_literal: true

module Conveyance
  class JavaScript
    class SourceComment < Data.define(:span, :traits)
      def self.from(file, facts)
        facts => { line:, before:, text:, after: }
        new(span: Span.new(place: Place.new(file:, line:), before:, text:, after:), traits: Traits.from(facts))
      end

      def to_s = traits.words.to_s

      def on(name) = span.comment(name:, text: to_s, homes: [name.file])
    end
  end
end
