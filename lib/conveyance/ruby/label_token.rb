# frozen_string_literal: true

module Conveyance
  class Ruby
    class LabelToken < Data.define(:type, :text, :column, :line)
      def self.from(token)
        type, text, column, line = token
        new(type:, text:, column:, line:)
      end

      def bare?(rest)
        return false unless rest.dig(0, 0) == :NEWLINE

        below, _text, start = rest.find { |other,| other != :NEWLINE }
        # Another label there shares its text with this one, and a text is this one's.
        start.to_i < column || (start == column && ![type, :TEXT].include?(below))
      end

      def empty_text
        # The marks around a label are two characters wide.
        [:TEXT, +"", column + text.size + 2, line]
      end
    end
  end
end
