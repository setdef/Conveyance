# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Documentation
      def initialize(reading)
        @declarations = reading.declarations
        @comments = reading.comments.group_by(&:name)
      end

      def entries = @declarations.to_h { |declaration| [declaration.names.first, Entry.new(place: declaration.place, text: texts(declaration).join("\n"))] }

      private def texts(declaration)
        # A getter and a setter with the same comment say it once.
        implemented = @comments.values_at(*declaration.names).flatten.compact.map(&:text).uniq
        [*implemented, declaration.text].reject(&:empty?)
      end
    end
  end
end
