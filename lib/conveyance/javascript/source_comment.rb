# frozen_string_literal: true

module Conveyance
  class JavaScript
    class SourceComment < Data.define(:span, :traits)
      def self.from(file, facts) = new(span: Span.from(file, facts), traits: Traits.from(facts))

      def to_s = traits.words.to_s

      def on(name) = Comment.new(place: span.place, name:, notice: "", text: to_s, lines: span.lines, homes: [name.file], removal: span.removal, revealed: "")
    end
  end
end
