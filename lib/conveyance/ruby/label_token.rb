# frozen_string_literal: true

module Conveyance
  class Ruby
    class LabelToken < Data.define(:type, :text, :column, :line)
      def self.from(token)
        type, text, column, line = token
        new(type:, text:, column:, line:)
      end

      def missing_text(rest)
        # The marks around a label are two characters wide.
        [:TEXT, +"", column + text.size + 2, line] if bare?(rest)
      end

      private def bare?(rest)
        below, _text, start = rest.find { |other,| other != :NEWLINE }
        # Another label there shares its text with this one, and a text is this one's.
        start.to_i < column || (start == column && ![type, :TEXT].include?(below))
      end
    end
  end
end
