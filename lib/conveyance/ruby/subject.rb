# frozen_string_literal: true

module Conveyance
  class Ruby
    class Subject
      def initialize(object)
        @object = object
      end

      def comments = attached.reject(&:empty?)

      def doc_comments(texts, manner, folders)
        comments.map do |comment|
          file = comment.location.relative_name
          DocComment.new(name:, comment:, block: texts.fetch(file).block_at(comment.line), manner:, homes: folders.homes(file))
        end
      end

      def entry = Entry.new(place: Place.new(file:, line: @object.line.to_i), text: yield(self))
    end
  end
end
