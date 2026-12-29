# frozen_string_literal: true

module Conveyance
  class JavaScript
    class SourceComment < Data.define(:span, :traits)
      def self.from(file, facts)
        facts => { line:, before:, text:, after: }
        new(span: Span.new(place: Place.new(file:, line:), before:, text:, after:), traits: Traits.from(facts))
      end

      def to_s = traits.words.to_s

      def bound_for(addresses)
        names = addresses.map(&:name)
        span.comment(names:, explained: addresses.flat_map(&:explained), text: to_s, homes: names.map(&:file).uniq)
      end

      def problem(name, parts) = Problem.about(name, span.place, parts)
    end
  end
end
