# frozen_string_literal: true

module Conveyance
  class Ruby
    class Subject
      def initialize(object)
        @object = object
      end

      def comments = attached.reject(&:empty?)

      def entry = Entry.new(place: Place.new(file:, line: @object.line.to_i), text: yield(self))
    end
  end
end
