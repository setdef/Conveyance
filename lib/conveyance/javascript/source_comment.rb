# frozen_string_literal: true

module Conveyance
  class JavaScript
    class SourceComment < Data.define(:span, :apart, :snippet, :checked, :links)
      def self.from(file, facts)
        facts => { line:, before:, text:, after:, apart:, snippet:, checked:, links: }
        new(span: Span.new(place: Place.new(file:, line:), before:, text:, after:), apart:, snippet:, checked:, links:)
      end

      def words = Words.in(span.text)

      def documents? = words.documentation? && !(apart && words.notice?)

      def objections(scope) = Objections.new(comment: self, scope:).to_a

      def on(name) = Comment.new(place: span.place, name:, notice: "", text: words.text, lines: span.lines, home: name.file, removal: span.removal, revealed: "")
    end
  end
end
