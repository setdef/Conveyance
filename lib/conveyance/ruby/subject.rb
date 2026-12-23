# frozen_string_literal: true

module Conveyance
  class Ruby
    class Subject
      def initialize(object)
        @object = object
      end

      def doc_comments(texts) = comments.reject(&:empty?).map { |comment| DocComment.new(name, comment, texts) }

      def entry = Entry.new(place: Place.new(file:, line: @object.line.to_i), text: SeenText.new(html: @object.description).to_s)
    end
  end
end
