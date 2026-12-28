# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NamespaceComment
      def initialize(name, headers, written)
        @name = name
        @headers = headers
        @written = written
      end

      def destination
        return Nowhere.shared(@name) if @headers.size > 1

        opening = @written.like(Pattern.new(@name.word).namespace, @headers)
        Destination.new(name: @name, statements: opening.take(1)) if opening.any?
      end
    end
  end
end
