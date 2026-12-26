# frozen_string_literal: true

module Conveyance
  class Ruby
    class Subject
      def initialize(object)
        @object = object
      end

      def comments = attached.reject(&:empty?)

      def doc_comments(texts, manner) = comments.map { |comment| DocComment.new(name:, comment:, block: texts.fetch(comment.location.relative_name).block_at(comment.line), manner:) }

      def entry = Entry.new(place: Place.new(file:, line: @object.line.to_i), text: yield(self))
    end
  end
end
