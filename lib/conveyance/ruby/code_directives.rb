# frozen_string_literal: true

module Conveyance
  class Ruby
    class CodeDirectives
      SHOWING = %w[startdoc stopdoc enddoc nodoc doc].freeze

      # RDoc starts to read a block comment below this.
      OPENING = /\A=begin.*\n/

      # Only a warning would have the name of the file, and QuietComment prints none.
      NOWHERE = File::NULL

      private_constant :OPENING, :NOWHERE

      def initialize(text, names)
        numbers = numbers_in(text, names)
        @found, @others = text.lines.partition.with_index { |_line, number| numbers.include?(number) }
      end

      def to_a = @found

      def rest = @others.join

      private def numbers_in(text, names)
        opening = text[OPENING].to_s
        words = text.delete_prefix(opening).gsub(/^[ \t]+(?=#)/, "")
        _said, found = QuietComment.parse(words, NOWHERE, opening.lines.size, :ruby) { |file| file }
        found.filter_map { |name, (_parameter, number)| number if names.include?(name.downcase) }
      end
    end
  end
end
