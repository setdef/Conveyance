# frozen_string_literal: true

module Conveyance
  class Ruby
    class Subject
      def initialize(object)
        @object = object
      end

      def doc_comments(texts) = comments.reject(&:empty?).map { |comment| DocComment.new(name, comment, texts) }

      def entry = Entry.new(place: Place.new(file:, line: @object.line.to_i), text: SeenText.new(html:).to_s)

      private def html
        # RDoc prints a fence or a table as text in every markup but Markdown.
        comments.each { |comment| comment.document = MarkedComment.of(comment).to_document }
        @object.description
      end
    end
  end
end
